"use strict";

// The board of the ultimate of GothamChess: White moves and has to give mate in one.
// The server knows the answer, this window only sends the move.
const GOTHAM_PIECES = { k: "king", q: "queen", r: "rook", b: "bishop", n: "knight", p: "pawn" };
const GOTHAM_VIDEO = "file://{resources}/videos/gotham_edit.webm";
const GOTHAM_VIDEO_TIME = 19;

let gothamGame = null;
let gothamSquares = {};
let gothamEditId = 0;
let gothamMusic = null;

// plays while the board is open
function GothamMusic(on) {
    if (gothamMusic !== null) Game.StopSound(gothamMusic);
    gothamMusic = on ? Game.EmitSound("gotham_think") : null;
}

function GothamParse(fen) {
    const pieces = {};
    fen.split(" ")[0].split("/").forEach(function (row, y) {
        let x = 0;
        for (const c of row) {
            if (c >= "1" && c <= "8") {
                x += Number(c);
            } else {
                pieces["abcdefgh"[x] + (8 - y)] = c;
                x++;
            }
        }
    });
    return pieces;
}

function GothamDraw() {
    const board = $("#GothamBoard");
    board.RemoveAndDeleteChildren();
    gothamSquares = {};
    for (let y = 0; y < 8; y++) {
        for (let x = 0; x < 8; x++) {
            const name = "abcdefgh"[x] + (8 - y);
            const square = $.CreatePanel("Panel", board, "Gotham_" + name);
            square.AddClass("GothamSquare");
            square.AddClass((x + y) % 2 ? "Dark" : "Light");
            square.style.position = (x * 75) + "px " + (y * 75) + "px 0px";
            square.SetPanelEvent("onactivate", function () { GothamClick(name); });
            gothamSquares[name] = square;
            GothamFill(name);
            if (x === 0) GothamCoord(square, String(8 - y), "Rank");
            if (y === 7) GothamCoord(square, "abcdefgh"[x], "File");
        }
    }
}

function GothamCoord(square, text, style) {
    const label = $.CreatePanel("Label", square, "");
    label.AddClass("GothamCoord");
    label.AddClass(style);
    label.text = text;
    label.hittest = false;
}

function GothamFill(name) {
    const square = gothamSquares[name];
    const piece = gothamGame.pieces[name];
    square.FindChildrenWithClassTraverse("GothamPiece").forEach(function (old) { old.DeleteAsync(0); });
    square.FindChildrenWithClassTraverse("GothamDot").forEach(function (old) { old.DeleteAsync(0); });
    square.SetHasClass("Taken", !!piece);
    square.SetHasClass("Mine", !!piece && piece === piece.toUpperCase());
    if (piece) {
        const image = $.CreatePanel("Image", square, "");
        image.AddClass("GothamPiece");
        image.hittest = false;
        image.SetImage("file://{images}/custom_game/gotham/" + (piece === piece.toUpperCase() ? "w_" : "b_") + GOTHAM_PIECES[piece.toLowerCase()] + ".png");
    }
    const dot = $.CreatePanel("Panel", square, "");
    dot.AddClass("GothamDot");
    dot.hittest = false;
}

function GothamPick(name) {
    gothamGame.picked = name;
    for (const key in gothamSquares) {
        gothamSquares[key].SetHasClass("Picked", key === name);
        gothamSquares[key].SetHasClass("CanGo", !!name && gothamGame.moves.indexOf(name + key) >= 0);
        if (name) gothamSquares[key].RemoveClass("Wrong");
    }
}

function GothamMove(from, to) {
    let piece = gothamGame.pieces[from];
    if (piece === "P" && to[1] === "8") piece = "Q";
    delete gothamGame.pieces[from];
    gothamGame.pieces[to] = piece;
    gothamGame.last = [from, to];
    GothamFill(from);
    GothamFill(to);
    gothamSquares[from].AddClass("Moved");
    gothamSquares[to].AddClass("Moved");
    Game.EmitSound("gotham_move");
}

function GothamClick(name) {
    if (!gothamGame || gothamGame.locked) return;
    const from = gothamGame.picked;
    if (from && gothamGame.moves.indexOf(from + name) >= 0) {
        gothamGame.locked = true;
        GothamPick(null);
        GothamMove(from, name);
        GameEvents.SendCustomGameEventToServer("gotham_board_move", { id: gothamGame.id, move: from + name });
        return;
    }
    const piece = gothamGame.pieces[name];
    GothamPick(piece && piece === piece.toUpperCase() && name !== from ? name : null);
}

function GothamGiveUp() {
    if (!gothamGame || gothamGame.locked) return;
    GameEvents.SendCustomGameEventToServer("gotham_board_give_up", { id: gothamGame.id });
}

function GothamTick(id) {
    if (!gothamGame || gothamGame.id !== id) return;
    const left = Math.max(0, gothamGame.end - Game.GetGameTime());
    $("#GothamTime").text = left.toFixed(1);
    $("#GothamBar").style.width = (100 * left / gothamGame.time) + "%";
    $.GetContextPanel().SetHasClass("Hurry", left < 3);
    // the server closes the window; this is only for the case when its message is lost
    if (left <= 0 && Game.GetGameTime() > gothamGame.end + 3) {
        GothamClose();
        return;
    }
    $.Schedule(0.05, function () { GothamTick(id); });
}

function GothamOpen(data) {
    gothamGame = {
        id: data.id,
        pieces: GothamParse(data.fen),
        moves: data.moves.split(" "),
        time: data.time,
        end: Game.GetGameTime() + data.time,
        picked: null,
        watch: !!data.watch,
        locked: !!data.watch,
    };
    GothamDraw();
    $("#GothamHint").text = $.Localize(gothamGame.watch ? "#gotham_board_watch" : "#gotham_board_hint");
    $.GetContextPanel().SetHasClass("Watch", gothamGame.watch);
    $("#GothamTarget").heroname = data.hero;
    $("#GothamTargetName").text = $.Localize("#" + data.hero);
    $.GetContextPanel().AddClass("Open");
    $.GetContextPanel().RemoveClass("Hurry");
    Game.EmitSound("gotham_board");
    GothamMusic(true);
    GothamTick(data.id);
}

function GothamClose() {
    GothamMusic(false);
    gothamGame = null;
    $.GetContextPanel().RemoveClass("Open");
    $.GetContextPanel().RemoveClass("Hurry");
}

// result: "mate" or "fail"
function GothamResult(data) {
    if (!gothamGame || gothamGame.id !== data.id) return;
    const game = gothamGame;
    GothamMusic(false);
    if (game.watch && data.move) GothamMove(data.move.slice(0, 2), data.move.slice(2, 4));
    const to = game.last ? game.last[1] : null;
    if (data.result === "mate") {
        game.locked = true;
        if (to) gothamSquares[to].AddClass("Mate");
        return;
    }
    if (to) {
        gothamSquares[to].RemoveClass("Moved");
        gothamSquares[to].AddClass("Wrong");
    }
    Game.EmitSound("gotham_wrong");
    game.locked = true;
    game.id = -1;
    $("#GothamHint").text = $.Localize(game.watch ? "#gotham_board_saved" : "#gotham_board_fail");
    $.Schedule(0.9, function () {
        if (gothamGame === game) GothamClose();
    });
}

function GothamHide(data) {
    if (gothamGame && gothamGame.id === data.id) GothamClose();
}

function GothamEditShow() {
    const id = ++gothamEditId;
    const root = $("#GothamEdit");
    GothamClose();
    root.RemoveAndDeleteChildren();
    const black = $.CreatePanel("Panel", root, "");
    black.AddClass("GothamEditBlack");
    black.hittest = false;
    const movie = $.CreatePanel("MoviePanel", black, "", {
        src: GOTHAM_VIDEO,
        repeat: "false",
        hittest: "false",
        autoplay: "onload",
        class: "GothamMovie",
    });
    movie.hittest = false;
    // the music starts together with the first frame, so its beats stay on the cuts
    let started = false;
    const start = function () {
        if (started || id !== gothamEditId) return;
        started = true;
        Game.EmitSound("gotham_edit");
    };
    $.RegisterEventHandler("MoviePlayerPlaybackStart", movie, start);
    $.Schedule(0.3, start);
    $.Schedule(GOTHAM_VIDEO_TIME, function () {
        if (id === gothamEditId) root.RemoveAndDeleteChildren();
    });
}

(function () {
    ["#GothamCatcher", "#GothamWindow"].forEach(function (id) {
        $(id).SetPanelEvent("onactivate", function () {});
        $(id).SetPanelEvent("oncontextmenu", function () {});
    });
    $("#GothamGiveUp").SetPanelEvent("onactivate", GothamGiveUp);
    GameEvents.Subscribe("gotham_board_open", GothamOpen);
    GameEvents.Subscribe("gotham_board_result", GothamResult);
    GameEvents.Subscribe("gotham_board_hide", GothamHide);
    GameEvents.Subscribe("gotham_edit_show", GothamEditShow);
})();
