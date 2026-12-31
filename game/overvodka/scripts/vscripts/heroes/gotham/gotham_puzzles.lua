-- Positions where White gives mate in one move. White is always to move.
-- The first twenty are made for this hero, the others are from real games: the open puzzle base of Lichess (CC0), https://database.lichess.org/#puzzles
-- fen: the position; moves: every legal move of White; mates: the moves that give mate.
-- The lists were made and checked by a program that knows the rules of chess.
return {
    {
        fen = "6k1/5ppp/8/8/8/8/5PPP/3R2K1",
        moves = "f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 d1c1 d1b1 d1a1 d1d2 d1d3 d1d4 d1d5 d1d6 d1d7 d1d8 d1e1 d1f1 g1f1 g1h1",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR",
        moves = "h5g4 h5f3 h5e2 h5d1 h5g5 h5f5 h5e5 h5g6 h5f7 h5h4 h5h3 h5h6 h5h7 c4b3 c4b5 c4a6 c4d3 c4e2 c4f1 c4d5 c4e6 c4f7 a2a3 a2a4 b2b3 b2b4 c2c3 d2d3 d2d4 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 b1c3 b1a3 e1d1 e1e2 e1f1 g1h3 g1f3 g1e2",
        mates = { ["h5f7"] = true },
    },
    {
        fen = "r5rk/pp4pp/8/2p3N1/8/2P5/PP3PPP/6K1",
        moves = "g5h7 g5f7 g5e6 g5h3 g5f3 g5e4 c3c4 a2a3 a2a4 b2b3 b2b4 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 g1f1 g1h1",
        mates = { ["g5f7"] = true },
    },
    {
        fen = "r1b2rk1/pppp1p1p/5PpQ/8/8/8/PPP2PPP/R5K1",
        moves = "h6g5 h6f4 h6e3 h6d2 h6c1 h6g6 h6g7 h6f8 h6h5 h6h4 h6h3 h6h7 a2a3 a2a4 b2b3 b2b4 c2c3 c2c4 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 a1b1 a1c1 a1d1 a1e1 a1f1 g1f1 g1h1",
        mates = { ["h6g7"] = true },
    },
    {
        fen = "7k/R6p/5N2/2p5/2P5/8/6PP/6K1",
        moves = "a7a6 a7a5 a7a4 a7a3 a7a2 a7a1 a7a8 a7b7 a7c7 a7d7 a7e7 a7f7 a7g7 a7h7 f6g8 f6h7 f6e8 f6d7 f6g4 f6h5 f6e4 f6d5 g2g3 g2g4 h2h3 h2h4 g1f1 g1f2 g1h1",
        mates = { ["a7h7"] = true },
    },
    {
        fen = "rn3r1k/pbppq1pp/1p2pN2/8/3PN2Q/3B4/PPP2PPP/R3K2R",
        moves = "f6g8 f6h7 f6e8 f6d7 f6g4 f6h5 f6d5 d4d5 e4g5 e4d6 e4c5 e4g3 e4d2 e4c3 h4g3 h4g4 h4f4 h4g5 h4h3 h4h5 h4h6 h4h7 d3c4 d3b5 d3a6 d3e2 d3f1 a2a3 a2a4 b2b3 b2b4 c2c3 c2c4 f2f3 f2f4 g2g3 g2g4 h2h3 a1b1 a1c1 a1d1 e1d1 e1d2 e1e2 e1f1 h1g1 h1f1",
        mates = { ["h4h7"] = true },
    },
    {
        fen = "1n2kb1r/p4ppp/4q3/4p1B1/4P3/8/PPP2PPP/2KR4",
        moves = "g5f4 g5e3 g5d2 g5f6 g5e7 g5d8 g5h4 g5h6 a2a3 a2a4 b2b3 b2b4 c2c3 c2c4 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 c1b1 c1d2 d1d2 d1d3 d1d4 d1d5 d1d6 d1d7 d1d8 d1e1 d1f1 d1g1 d1h1",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "2kr3r/p2n1ppp/2p5/8/5B2/8/PPP1BPPP/2K5",
        moves = "f4e3 f4d2 f4e5 f4d6 f4c7 f4b8 f4g3 f4g5 f4h6 a2a3 a2a4 b2b3 b2b4 c2c3 c2c4 e2d1 e2d3 e2c4 e2b5 e2a6 e2f1 e2f3 e2g4 e2h5 f2f3 g2g3 g2g4 h2h3 h2h4 c1b1 c1d1 c1d2",
        mates = { ["e2a6"] = true },
    },
    {
        fen = "5r2/4Nppk/8/8/8/3R4/5PPP/6K1",
        moves = "e7g8 e7c8 e7f5 e7g6 e7d5 e7c6 d3c3 d3b3 d3a3 d3d2 d3d1 d3d4 d3d5 d3d6 d3d7 d3d8 d3e3 d3f3 d3g3 d3h3 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 g1f1 g1h1",
        mates = { ["d3h3"] = true },
    },
    {
        fen = "3rkr2/8/7Q/8/8/8/5PPP/6K1",
        moves = "h6g5 h6f4 h6e3 h6d2 h6c1 h6g6 h6f6 h6e6 h6d6 h6c6 h6b6 h6a6 h6g7 h6f8 h6h5 h6h4 h6h3 h6h7 h6h8 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 g1f1 g1h1",
        mates = { ["h6e6"] = true },
    },
    {
        fen = "5rk1/5p1p/5B2/8/8/5R2/6PP/7K",
        moves = "f6e5 f6d4 f6c3 f6b2 f6a1 f6e7 f6d8 f6g5 f6h4 f6g7 f6h8 f3e3 f3d3 f3c3 f3b3 f3a3 f3f2 f3f1 f3f4 f3f5 f3g3 f3h3 g2g3 g2g4 h2h3 h2h4 h1g1",
        mates = { ["f3g3"] = true },
    },
    {
        fen = "6k1/5ppp/8/8/8/1Q6/1B3PPP/6K1",
        moves = "b3a2 b3a3 b3a4 b3b4 b3b5 b3b6 b3b7 b3b8 b3c2 b3d1 b3c3 b3d3 b3e3 b3f3 b3g3 b3h3 b3c4 b3d5 b3e6 b3f7 b2a1 b2a3 b2c1 b2c3 b2d4 b2e5 b2f6 b2g7 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 g1f1 g1h1",
        mates = { ["b3b8"] = true },
    },
    {
        fen = "7k/6pp/8/6N1/2Q5/8/5PPP/6K1",
        moves = "g5h7 g5f7 g5e6 g5h3 g5f3 g5e4 c4b3 c4a2 c4b4 c4a4 c4b5 c4a6 c4c3 c4c2 c4c1 c4c5 c4c6 c4c7 c4c8 c4d3 c4e2 c4f1 c4d4 c4e4 c4f4 c4g4 c4h4 c4d5 c4e6 c4f7 c4g8 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 g1f1 g1h1",
        mates = { ["c4c8"] = true },
    },
    {
        fen = "kr6/pp6/8/1N6/8/8/6PP/6K1",
        moves = "b5c7 b5d6 b5a7 b5c3 b5d4 b5a3 g2g3 g2g4 h2h3 h2h4 g1f1 g1f2 g1h1",
        mates = { ["b5c7"] = true },
    },
    {
        fen = "r2q1rk1/pp3pp1/2n4p/8/8/2B3Q1/PP3PPP/6K1",
        moves = "c3b4 c3a5 c3d2 c3e1 c3d4 c3e5 c3f6 c3g7 g3f3 g3e3 g3d3 g3f4 g3e5 g3d6 g3c7 g3b8 g3g4 g3g5 g3g6 g3g7 g3h3 g3h4 a2a3 a2a4 b2b3 b2b4 f2f3 f2f4 h2h3 h2h4 g1f1 g1h1",
        mates = { ["g3g7"] = true },
    },
    {
        fen = "r3k3/p7/4K3/8/8/8/P7/7R",
        moves = "e6d5 e6d6 e6e5 e6f5 e6f6 a2a3 a2a4 h1g1 h1f1 h1e1 h1d1 h1c1 h1b1 h1a1 h1h2 h1h3 h1h4 h1h5 h1h6 h1h7 h1h8",
        mates = { ["h1h8"] = true },
    },
    {
        fen = "2k5/P1p5/2K5/8/8/8/8/8",
        moves = "a7a8 c6b5 c6c5 c6d5",
        mates = { ["a7a8"] = true },
    },
    {
        fen = "k1K5/8/1P6/8/8/8/8/6B1",
        moves = "c8c7 c8d7 c8d8 b6b7 g1f2 g1e3 g1d4 g1c5 g1h2",
        mates = { ["b6b7"] = true },
    },
    {
        fen = "r1bq1rk1/ppp2ppp/3b4/6N1/3n4/3B3Q/PPP2PPP/R1B2RK1",
        moves = "g5h7 g5f7 g5e6 g5f3 g5e4 d3c4 d3b5 d3a6 d3e2 d3e4 d3f5 d3g6 d3h7 h3g3 h3f3 h3e3 h3g4 h3f5 h3e6 h3d7 h3c8 h3h4 h3h5 h3h6 h3h7 a2a3 a2a4 b2b3 b2b4 c2c3 c2c4 f2f3 f2f4 g2g3 g2g4 a1b1 c1d2 c1e3 c1f4 f1e1 f1d1 g1h1",
        mates = { ["h3h7"] = true },
    },
    {
        fen = "r4rk1/pp3p1p/2p3pB/8/8/2Q5/PP3PPP/6K1",
        moves = "h6g5 h6f4 h6e3 h6d2 h6c1 h6g7 h6f8 c3b3 c3a3 c3b4 c3a5 c3c2 c3c1 c3c4 c3c5 c3c6 c3d2 c3e1 c3d3 c3e3 c3f3 c3g3 c3h3 c3d4 c3e5 c3f6 c3g7 c3h8 a2a3 a2a4 b2b3 b2b4 f2f3 f2f4 g2g3 g2g4 h2h3 h2h4 g1f1 g1h1",
        mates = { ["c3g7"] = true },
    },
    {
        fen = "rnb1kr2/pp1p1pQp/2p4B/3qP3/8/2n3K1/P1P2PPP/5BNR",
        moves = "g7h8 g7g8 g7f8 g7h7 g7f7 g7g6 g7f6 g7g5 g7g4 h6g5 h6f4 h6e3 h6d2 h6c1 g3h4 g3g4 g3f4 g3h3 g1h3 g1f3 g1e2 f1a6 f1b5 f1c4 f1d3 f1e2 e5e6 h2h3 f2f3 a2a3 h2h4 f2f4 a2a4",
        mates = { ["g7f8"] = true },
    },
    {
        fen = "2r2rk1/p1q2ppp/1pn1p1n1/3p2NQ/NP1P4/2P4P/P4PP1/R4RK1",
        moves = "h5h7 h5h6 h5g6 h5h4 h5g4 h5f3 h5e2 h5d1 g5h7 g5f7 g5e6 g5e4 g5f3 a4b6 a4c5 a4b2 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 b4b5 h3h4 c3c4 g2g3 f2f3 a2a3 g2g4 f2f4",
        mates = { ["h5h7"] = true },
    },
    {
        fen = "5r1k/6pp/8/5p2/r7/QP1q4/PKR3P1/4q3",
        moves = "a3f8 a3e7 a3d6 a3c5 a3b4 a3a4 c2c8 c2c7 c2c6 c2c5 c2c4 c2c3 c2f2 c2e2 c2d2 c2c1 b3a4 b3b4 g2g3 g2g4",
        mates = { ["a3f8"] = true },
    },
    {
        fen = "rnb2r2/ppp1qppk/4N3/2bpP3/3p2Q1/8/PPP2PPP/RNB2RK1",
        moves = "e6f8 e6d8 e6g7 e6c7 e6g5 e6c5 e6f4 e6d4 g4g7 g4g6 g4h5 g4g5 g4f5 g4h4 g4f4 g4e4 g4d4 g4h3 g4g3 g4f3 g4e2 g4d1 g1h1 f1e1 f1d1 c1h6 c1g5 c1f4 c1e3 c1d2 b1c3 b1a3 b1d2 h2h3 g2g3 f2f3 c2c3 b2b3 a2a3 h2h4 f2f4 c2c4 b2b4 a2a4",
        mates = { ["g4g7"] = true },
    },
    {
        fen = "r1b2r2/1pk5/p3RbBp/3Q2p1/8/7P/PqP2PP1/R5K1",
        moves = "g6e8 g6h7 g6f7 g6h5 g6f5 g6e4 g6d3 e6e8 e6e7 e6f6 e6d6 e6c6 e6b6 e6a6 e6e5 e6e4 e6e3 e6e2 e6e1 d5d8 d5d7 d5b7 d5d6 d5c6 d5g5 d5f5 d5e5 d5c5 d5b5 d5a5 d5e4 d5d4 d5c4 d5f3 d5d3 d5b3 d5d2 d5d1 g1h2 g1h1 g1f1 a1f1 a1e1 a1d1 a1c1 a1b1 h3h4 g2g3 f2f3 c2c3 a2a3 g2g4 f2f4 c2c4 a2a4",
        mates = { ["d5d6"] = true },
    },
    {
        fen = "1k2r3/p1p5/1p6/1P4p1/5r2/1P3B2/3N1K2/4R3",
        moves = "f2g3 f2g2 f2g1 f2f1 d2e4 d2c4 d2f1 d2b1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1h1 e1g1 e1f1 e1d1 e1c1 e1b1 e1a1 b3b4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "1R2r2k/6R1/p1p2P1p/2P5/8/P6P/6K1/2q5",
        moves = "b8e8 b8d8 b8c8 b8a8 b8b7 b8b6 b8b5 b8b4 b8b3 b8b2 b8b1 g7g8 g7h7 g7f7 g7e7 g7d7 g7c7 g7b7 g7a7 g7g6 g7g5 g7g4 g7g3 g2g3 g2f3 g2h2 g2f2 f6f7 h3h4 a3a4",
        mates = { ["b8e8"] = true },
    },
    {
        fen = "6k1/5R1p/4pppB/8/8/4P1Pn/5r1P/4K3",
        moves = "f7f8 f7h7 f7g7 f7e7 f7d7 f7c7 f7b7 f7a7 f7f6 h6f8 h6g7 h6g5 h6f4 e1d1 g3g4 e3e4",
        mates = { ["f7f8"] = true },
    },
    {
        fen = "4k3/1R6/4K1p1/1p3r2/8/8/8/8",
        moves = "b7b8 b7h7 b7g7 b7f7 b7e7 b7d7 b7c7 b7a7 b7b6 b7b5 e6d6",
        mates = { ["b7b8"] = true },
    },
    {
        fen = "8/R7/8/8/6r1/5K2/6p1/5k2",
        moves = "a7a8 a7h7 a7g7 a7f7 a7e7 a7d7 a7c7 a7b7 a7a6 a7a5 a7a4 a7a3 a7a2 a7a1 f3g4 f3e3",
        mates = { ["a7a1"] = true },
    },
    {
        fen = "3q2kb/p6p/2b1p1pB/8/2B5/1P5P/P4PP1/6K1",
        moves = "h6f8 h6g7 h6g5 h6f4 h6e3 h6d2 h6c1 c4e6 c4a6 c4d5 c4b5 c4d3 c4e2 c4f1 g1h2 g1h1 g1f1 h3h4 b3b4 g2g3 f2f3 a2a3 g2g4 f2f4 a2a4",
        mates = { ["c4e6"] = true },
    },
    {
        fen = "k2r1b1r/p5pp/2p5/8/2Pp1B2/3b2P1/PP3PBP/RN4K1",
        moves = "f4b8 f4c7 f4h6 f4d6 f4g5 f4e5 f4e3 f4d2 f4c1 g2c6 g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 g1h1 b1c3 b1a3 b1d2 c4c5 g3g4 h2h3 f2f3 b2b3 a2a3 h2h4 b2b4 a2a4",
        mates = { ["g2c6"] = true },
    },
    {
        fen = "r1bqkbnr/5ppp/pn1p4/1ppP4/8/5N2/PPP1BPPP/RNBQR1K1",
        moves = "f3g5 f3e5 f3h4 f3d4 f3d2 e2b5 e2c4 e2d3 e2f1 g1h1 g1f1 e1f1 d1d4 d1d3 d1d2 c1h6 c1g5 c1f4 c1e3 c1d2 b1c3 b1a3 b1d2 h2h3 g2g3 c2c3 b2b3 a2a3 h2h4 g2g4 c2c4 b2b4 a2a4",
        mates = { ["e2b5"] = true },
    },
    {
        fen = "1r3rk1/p4pBp/1n6/4b3/6R1/1q5P/P5P1/5R1K",
        moves = "g7h8 g7f8 g7h6 g7f6 g7e5 g4g6 g4g5 g4h4 g4f4 g4e4 g4d4 g4c4 g4b4 g4a4 g4g3 h1g1 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 a2b3 h3h4 g2g3 a2a3 a2a4",
        mates = { ["g7f6"] = true, ["g7e5"] = true },
    },
    {
        fen = "6rk/q2p1pbp/p2N4/1pr1P3/4R3/5PBP/PP3P2/4R1K1",
        moves = "d6e8 d6c8 d6f7 d6b7 d6f5 d6b5 d6c4 e4h4 e4g4 e4f4 e4d4 e4c4 e4b4 e4a4 e4e3 e4e2 g3h4 g3f4 g3h2 g1h2 g1g2 g1h1 g1f1 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 e1a1 e5e6 h3h4 f3f4 b2b3 a2a3 b2b4 a2a4",
        mates = { ["d6f7"] = true },
    },
    {
        fen = "r1b3rk/2p3pp/p1Pp3N/2b1p3/p7/2P5/PP3PPP/R4RK1",
        moves = "h6g8 h6f7 h6f5 h6g4 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 c3c4 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4",
        mates = { ["h6f7"] = true },
    },
    {
        fen = "2kr2nr/pp2q1p1/4P2p/1N1pB3/8/8/PP4PP/n2K1B1R",
        moves = "e5b8 e5g7 e5c7 e5f6 e5d6 e5f4 e5d4 e5g3 e5c3 b5c7 b5a7 b5d6 b5d4 b5c3 b5a3 h1g1 f1c4 f1d3 f1e2 d1e2 d1d2 d1e1 d1c1 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["b5a7"] = true },
    },
    {
        fen = "r5rk/1bq1bp1p/pp1p1n1Q/2p1pPN1/P3PnP1/1BNP4/1PP4P/R4RK1",
        moves = "h6f8 h6h7 h6g7 h6g6 h6f6 h6h5 h6h4 h6h3 g5h7 g5f7 g5e6 g5h3 g5f3 c3d5 c3b5 c3e2 c3a2 c3d1 c3b1 b3f7 b3e6 b3d5 b3c4 b3a2 g1f2 g1h1 f1f4 f1f3 f1f2 f1e1 f1d1 f1c1 f1b1 a1a3 a1a2 a1e1 a1d1 a1c1 a1b1 a4a5 d3d4 h2h3 h2h4",
        mates = { ["g5f7"] = true },
    },
    {
        fen = "r1b2rk1/pp1nbpp1/1q2p2p/3pP3/1n1P4/3Q1N2/PPB1NPPP/R1B2RK1",
        moves = "f3g5 f3h4 f3d2 f3e1 d3h7 d3g6 d3a6 d3f5 d3b5 d3e4 d3c4 d3e3 d3c3 d3b3 d3a3 d3d2 d3d1 e2f4 e2g3 e2c3 c2a4 c2b3 c2d1 c2b1 g1h1 f1e1 f1d1 c1h6 c1g5 c1f4 c1e3 c1d2 a1b1 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 a2a4",
        mates = { ["d3h7"] = true },
    },
    {
        fen = "r1b1r1k1/1p3ppp/p4q2/8/Q2n4/3P4/PP3PPP/2KR1B1R",
        moves = "a4e8 a4d7 a4c6 a4a6 a4b5 a4a5 a4d4 a4c4 a4b4 a4b3 a4a3 a4c2 h1g1 f1e2 d1d2 d1e1 c1d2 c1b1 h2h3 g2g3 f2f3 b2b3 a2a3 h2h4 g2g4 f2f4 b2b4",
        mates = { ["a4e8"] = true },
    },
    {
        fen = "r1b2rk1/1p3pp1/p1nppq2/6N1/7Q/2N5/PPP2PPP/2KR3R",
        moves = "g5h7 g5f7 g5e6 g5e4 g5h3 g5f3 h4h8 h4h7 h4h6 h4h5 h4g4 h4f4 h4e4 h4d4 h4c4 h4b4 h4a4 h4h3 h4g3 c3d5 c3b5 c3e4 c3a4 c3e2 c3b1 h1g1 h1f1 h1e1 d1d6 d1d5 d1d4 d1d3 d1d2 d1g1 d1f1 d1e1 c1d2 c1b1 h2h3 g2g3 f2f3 b2b3 a2a3 g2g4 f2f4 b2b4 a2a4",
        mates = { ["h4h7"] = true },
    },
    {
        fen = "r4r1k/ppq2b1p/3b1npN/2p2NQ1/3pp3/3P4/PPP1BPPP/R4RK1",
        moves = "h6g8 h6f7 h6g4 g5g6 g5f6 g5h5 g5h4 g5g4 g5f4 g5g3 g5e3 g5d2 g5c1 f5g7 f5e7 f5d6 f5h4 f5d4 f5g3 f5e3 e2h5 e2g4 e2f3 e2d1 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 d3e4 h2h3 g2g3 f2f3 c2c3 b2b3 a2a3 h2h4 g2g4 f2f4 c2c4 b2b4 a2a4",
        mates = { ["g5f6"] = true },
    },
    {
        fen = "2b2b1k/6p1/1p5p/p7/3qB3/P6P/1P4P1/5R1K",
        moves = "e4a8 e4h7 e4b7 e4g6 e4c6 e4f5 e4d5 e4f3 e4d3 e4c2 e4b1 h1h2 f1f8 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 h3h4 a3a4 g2g3 b2b3 g2g4 b2b4",
        mates = { ["f1f8"] = true },
    },
    {
        fen = "4rr2/2b2p2/p7/2pb4/1p3N1k/3P3P/PPP2R1K/6R1",
        moves = "f2f3 f2g2 f2e2 f2d2 f2f1 g1g8 g1g7 g1g6 g1g5 g1g4 g1g3 g1g2 g1h1 g1f1 g1e1 g1d1 g1c1 g1b1 g1a1 d3d4 c2c3 b2b3 a2a3 c2c4 a2a4",
        mates = { ["g1g4"] = true },
    },
    {
        fen = "3r1k2/p3qBpp/4P3/4nb2/1Q6/2P5/P5PP/K2R4",
        moves = "f7g8 f7e8 f7g6 f7h5 b4b8 b4e7 b4b7 b4d6 b4b6 b4c5 b4b5 b4a5 b4h4 b4g4 b4f4 b4e4 b4d4 b4c4 b4a4 b4b3 b4a3 b4b2 b4b1 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1h1 d1g1 d1f1 d1e1 d1c1 d1b1 a1b2 c3c4 h2h3 g2g3 a2a3 h2h4 g2g4 a2a4",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "r5kr/pb1n1R1p/4p1pP/1p2n3/1Pp1p2N/P2p4/6P1/5R1K",
        moves = "f7f8 f7h7 f7g7 f7e7 f7d7 f7f6 f7f5 f7f4 f7f3 f7f2 h4g6 h4f5 h4f3 h1h2 h1g1 f1f6 f1f5 f1f4 f1f3 f1f2 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 a3a4 g2g3 g2g4",
        mates = { ["f7g7"] = true },
    },
    {
        fen = "3rr3/ppb2p2/2pq1k2/3ppN2/4P3/PP1P1K2/1BP2P2/6RR",
        moves = "f5g7 f5e7 f5h6 f5d6 f5h4 f5d4 f5g3 f5e3 f3g4 f3g3 f3e3 f3g2 f3e2 b2e5 b2d4 b2c3 b2c1 b2a1 h1h8 h1h7 h1h6 h1h5 h1h4 h1h3 h1h2 g1g8 g1g7 g1g6 g1g5 g1g4 g1g3 g1g2 g1f1 g1e1 g1d1 g1c1 g1b1 g1a1 e4d5 d3d4 b3b4 a3a4 c2c3 c2c4",
        mates = { ["h1h6"] = true },
    },
    {
        fen = "4k3/4P3/3PK3/8/8/8/8/6q1",
        moves = "e6f6 e6f5 e6e5 e6d5 d6d7",
        mates = { ["d6d7"] = true },
    },
    {
        fen = "6rk/pb2qP2/1p1r3p/2p5/2BPpP2/2P5/PP1B2PP/R5K1",
        moves = "c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c4f1 d2e3 d2e1 d2c1 g1f2 g1h1 g1f1 a1f1 a1e1 a1d1 a1c1 a1b1 f7g8 d4c5 f7f8 f4f5 d4d5 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["f7g8"] = true },
    },
    {
        fen = "2B5/5b2/R5p1/3pk2p/8/3K1PP1/1r6/8",
        moves = "c8d7 c8b7 c8e6 c8f5 c8g4 c8h3 a6a8 a6a7 a6g6 a6f6 a6e6 a6d6 a6c6 a6b6 a6a5 a6a4 a6a3 a6a2 a6a1 d3e3 d3c3 g3g4 f3f4",
        mates = { ["f3f4"] = true },
    },
    {
        fen = "5rkb/R7/2p3PP/7K/4P3/8/P3r3/8",
        moves = "a7a8 a7h7 a7g7 a7f7 a7e7 a7d7 a7c7 a7b7 a7a6 a7a5 a7a4 a7a3 h5g5 h5h4 h5g4 h6h7 g6g7 e4e5 a2a3 a2a4",
        mates = { ["h6h7"] = true },
    },
    {
        fen = "r1bqkb1r/1p3ppp/2n5/1pppP3/8/2P2Q2/P1PPN1PP/R1B2RK1",
        moves = "f3f7 f3f6 f3h5 f3f5 f3d5 f3g4 f3f4 f3e4 f3h3 f3g3 f3e3 f3d3 f3f2 e2f4 e2d4 e2g3 g1f2 g1h1 f1f2 f1e1 f1d1 c1a3 c1b2 a1b1 e5e6 c3c4 h2h3 g2g3 d2d3 a2a3 h2h4 g2g4 d2d4 a2a4",
        mates = { ["f3f7"] = true },
    },
    {
        fen = "2R1br1k/7p/6p1/2Qp1p2/q2P1P1P/4P1P1/8/6K1",
        moves = "c8e8 c8d8 c8b8 c8a8 c8c7 c8c6 c5f8 c5e7 c5c7 c5a7 c5d6 c5c6 c5b6 c5d5 c5b5 c5a5 c5c4 c5b4 c5c3 c5a3 c5c2 c5c1 g1h2 g1g2 g1f2 g1h1 g1f1 h4h5 g3g4 e3e4",
        mates = { ["c5f8"] = true },
    },
    {
        fen = "8/8/2p3pk/3b2p1/3Q4/5PK1/r5P1/8",
        moves = "d4h8 d4g7 d4a7 d4f6 d4b6 d4e5 d4d5 d4c5 d4h4 d4g4 d4f4 d4e4 d4c4 d4b4 d4a4 d4e3 d4d3 d4c3 d4f2 d4d2 d4b2 d4g1 d4d1 d4a1 g3g4 g3h3 g3h2 f3f4",
        mates = { ["d4h8"] = true },
    },
    {
        fen = "rnb1k2r/ppp3pp/8/5pBq/N1BQ2n1/8/PPP1NPPb/R4R1K",
        moves = "g5d8 g5e7 g5h6 g5f6 g5h4 g5f4 g5e3 g5d2 g5c1 d4d8 d4g7 d4d7 d4a7 d4f6 d4d6 d4b6 d4e5 d4d5 d4c5 d4g4 d4f4 d4e4 d4e3 d4d3 d4c3 d4d2 d4d1 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 a4b6 a4c5 a4c3 e2f4 e2g3 e2c3 e2g1 e2c1 f1g1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 g2g3 f2f3 c2c3 b2b3 a2a3 f2f4 b2b4",
        mates = { ["d4d8"] = true },
    },
    {
        fen = "r6k/1p5p/p1n2r2/4ppB1/2Bp4/8/P1q2PP1/R4RK1",
        moves = "g5h6 g5f6 g5h4 g5f4 g5e3 g5d2 g5c1 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 g1h2 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 g2g3 f2f3 a2a3 g2g4 f2f4 a2a4",
        mates = { ["g5f6"] = true },
    },
    {
        fen = "2kr3r/B1pqbpp1/1p5p/3Pp3/2B5/3P1Q1P/PPP3P1/5RK1",
        moves = "a7b8 a7b6 c4a6 c4b5 c4b3 f3f7 f3f6 f3h5 f3f5 f3g4 f3f4 f3e4 f3g3 f3e3 f3f2 f3e2 f3d1 g1h2 g1f2 g1h1 f1f2 f1e1 f1d1 f1c1 f1b1 f1a1 d5d6 h3h4 d3d4 g2g3 c2c3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["c4a6"] = true },
    },
    {
        fen = "r3r2k/1p1b3p/p2P1q2/3B4/8/2B5/PP4PP/R5K1",
        moves = "d5g8 d5f7 d5b7 d5e6 d5c6 d5e4 d5c4 d5f3 d5b3 c3f6 c3e5 c3a5 c3d4 c3b4 c3d2 c3e1 g1h1 a1f1 a1e1 a1d1 a1c1 a1b1 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["c3f6"] = true },
    },
    {
        fen = "4r3/8/p7/Pk2q3/5pB1/2Q4P/6PK/8",
        moves = "g4c8 g4d7 g4e6 g4h5 g4f5 g4f3 g4e2 g4d1 c3c8 c3c7 c3c6 c3e5 c3c5 c3d4 c3c4 c3b4 c3g3 c3f3 c3e3 c3d3 c3b3 c3a3 c3d2 c3c2 c3b2 c3e1 c3c1 c3a1 h2h1 h2g1 h3h4 g2g3",
        mates = { ["g4d7"] = true },
    },
    {
        fen = "r5rk/p1q1ppbp/2p5/3pNp2/3Pn3/B3P3/2P2PPP/R2Q1RK1",
        moves = "e5f7 e5d7 e5g6 e5c6 e5g4 e5c4 e5f3 e5d3 a3e7 a3d6 a3c5 a3b4 a3b2 a3c1 g1h1 f1e1 d1h5 d1g4 d1f3 d1d3 d1e2 d1d2 d1e1 d1c1 d1b1 a1a2 a1c1 a1b1 h2h3 g2g3 f2f3 c2c3 h2h4 g2g4 f2f4 c2c4",
        mates = { ["e5f7"] = true },
    },
    {
        fen = "6rk/6bp/1q1p2pN/p7/8/7P/6P1/5R1K",
        moves = "h6g8 h6f7 h6f5 h6g4 h1h2 f1f8 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 h3h4 g2g3 g2g4",
        mates = { ["h6f7"] = true },
    },
    {
        fen = "4NQ2/pr3p1k/4p1pq/3pP3/1PpP3p/2n4P/5PP1/R4K2",
        moves = "f8h8 f8g8 f8g7 f8f7 f8e7 f8h6 f8d6 f8c5 e8g7 e8c7 e8f6 e8d6 f1g1 f1e1 a1a7 a1a6 a1a5 a1a4 a1a3 a1a2 a1e1 a1d1 a1c1 a1b1 b4b5 g2g3 f2f3 g2g4 f2f4",
        mates = { ["e8f6"] = true },
    },
    {
        fen = "6k1/p7/3p2K1/1ppr3p/6p1/6P1/8/4R3",
        moves = "g6h6 g6f6 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1h1 e1g1 e1f1 e1d1 e1c1 e1b1 e1a1",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "8/8/R7/8/5pp1/2r4k/5K2/8",
        moves = "a6a8 a6a7 a6h6 a6g6 a6f6 a6e6 a6d6 a6c6 a6b6 a6a5 a6a4 a6a3 a6a2 a6a1 f2e2 f2g1 f2f1 f2e1",
        mates = { ["a6h6"] = true },
    },
    {
        fen = "1k6/7r/1p3p2/4rb2/6p1/6P1/5PB1/R1R3K1",
        moves = "g2a8 g2b7 g2c6 g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 g1f1 c1c8 c1c7 c1c6 c1c5 c1c4 c1c3 c1c2 c1f1 c1e1 c1d1 c1b1 a1a8 a1a7 a1a6 a1a5 a1a4 a1a3 a1a2 a1b1 f2f3 f2f4",
        mates = { ["a1a8"] = true },
    },
    {
        fen = "8/R7/bp1pk1p1/2nNp3/4P3/3P1r2/PPP5/2K5",
        moves = "a7a8 a7h7 a7g7 a7f7 a7e7 a7d7 a7c7 a7b7 a7a6 d5e7 d5c7 d5f6 d5b6 d5f4 d5b4 d5e3 d5c3 c1d2 c1d1 c1b1 d3d4 c2c3 b2b3 a2a3 c2c4 b2b4 a2a4",
        mates = { ["a7e7"] = true },
    },
    {
        fen = "2rk1b1r/ppNn1ppp/q7/1N1p3n/1P6/2P5/P4PPP/R1B1R1K1",
        moves = "c7e8 c7a8 c7e6 c7a6 c7d5 b5a7 b5d6 b5d4 b5a3 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 c1h6 c1g5 c1f4 c1e3 c1a3 c1d2 c1b2 a1b1 c3c4 h2h3 g2g3 f2f3 a2a3 h2h4 g2g4 f2f4 a2a4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "r1b3k1/pp4pp/1q2pb2/3pn3/Qp1P4/2P1P3/4B1PP/RN4K1",
        moves = "a4e8 a4d7 a4a7 a4c6 a4a6 a4b5 a4a5 a4b4 a4b3 a4a3 a4c2 a4a2 a4d1 e2a6 e2h5 e2b5 e2g4 e2c4 e2f3 e2d3 e2f1 e2d1 g1f2 g1h1 g1f1 b1a3 b1d2 a1a3 a1a2 d4e5 c3b4 e3e4 c3c4 h2h3 g2g3 h2h4 g2g4",
        mates = { ["a4e8"] = true },
    },
    {
        fen = "r1bqk2r/ppp2ppp/3b4/4p2Q/2Bn3n/2NP4/PPP2P1P/R1B2KNR",
        moves = "h5h7 h5f7 h5h6 h5g6 h5g5 h5f5 h5e5 h5h4 h5g4 h5f3 h5e2 h5d1 c4f7 c4e6 c4a6 c4d5 c4b5 c4b3 c3d5 c3b5 c3e4 c3a4 c3e2 c3d1 c3b1 g1h3 g1f3 g1e2 f1e1 c1h6 c1g5 c1f4 c1e3 c1d2 a1b1 h2h3 f2f3 b2b3 a2a3 f2f4 b2b4 a2a4",
        mates = { ["h5f7"] = true },
    },
    {
        fen = "8/k1N4p/1pQ5/4q3/P7/KP6/3r3P/8",
        moves = "c7e8 c7a8 c7e6 c7a6 c7d5 c7b5 c6e8 c6a8 c6d7 c6b7 c6h6 c6g6 c6f6 c6e6 c6d6 c6b6 c6d5 c6c5 c6b5 c6e4 c6c4 c6f3 c6c3 c6g2 c6c2 c6h1 c6c1 a3b4 a4a5 b3b4 h2h3 h2h4",
        mates = { ["c6a8"] = true },
    },
    {
        fen = "rn3r2/ppq2p2/4pk2/2p4Q/2B4P/7b/P1P1KP2/6R1",
        moves = "h5h8 h5h7 h5f7 h5h6 h5g6 h5g5 h5f5 h5e5 h5d5 h5c5 h5g4 h5f3 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 e2f3 e2e3 e2d3 e2d2 e2e1 e2d1 g1g8 g1g7 g1g6 g1g5 g1g4 g1g3 g1g2 g1h1 g1f1 g1e1 g1d1 g1c1 g1b1 g1a1 f2f3 c2c3 a2a3 f2f4 a2a4",
        mates = { ["h5g5"] = true },
    },
    {
        fen = "r1n2rk1/1p1b1ppp/p3pb2/2p3N1/2pP3P/qP1QP3/P4PPB/1R3K1R",
        moves = "g5h7 g5f7 g5e6 g5e4 g5h3 g5f3 d3h7 d3g6 d3f5 d3e4 d3c4 d3c3 d3e2 d3d2 d3c2 d3d1 h2b8 h2c7 h2d6 h2e5 h2f4 h2g3 h2g1 h1g1 f1e2 f1g1 f1e1 b1b2 b1e1 b1d1 b1c1 b1a1 d4c5 b3c4 h4h5 d4d5 e3e4 b3b4 g2g3 f2f3 g2g4 f2f4",
        mates = { ["d3h7"] = true },
    },
    {
        fen = "rn1q4/ppp1RQpk/6p1/1b1p4/3P4/2P5/PP4PP/6K1",
        moves = "f7g8 f7f8 f7e8 f7g7 f7g6 f7f6 f7e6 f7f5 f7d5 f7f4 f7f3 f7f2 f7f1 e7e8 e7d7 e7c7 e7e6 e7e5 e7e4 e7e3 e7e2 e7e1 g1f2 g1h1 c3c4 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["f7g7"] = true },
    },
    {
        fen = "8/8/2Q1p2p/1p2qp1k/1p4pP/P3P1P1/5PK1/8",
        moves = "c6e8 c6c8 c6a8 c6d7 c6c7 c6b7 c6e6 c6d6 c6b6 c6a6 c6d5 c6c5 c6b5 c6e4 c6c4 c6f3 c6c3 c6c2 c6c1 g2h2 g2h1 g2g1 g2f1 a3b4 e3e4 a3a4 f2f3 f2f4",
        mates = { ["c6e8"] = true },
    },
    {
        fen = "r3kr2/ppp2p2/4bQ1p/3Np3/2q1P3/8/PP4PP/n4R1K",
        moves = "f6h8 f6d8 f6g7 f6f7 f6e7 f6h6 f6g6 f6e6 f6g5 f6f5 f6e5 f6h4 f6f4 f6f3 f6f2 d5e7 d5c7 d5b6 d5f4 d5b4 d5e3 d5c3 h1g1 f1f5 f1f4 f1f3 f1f2 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["f6e7"] = true },
    },
    {
        fen = "k1q2R2/1p6/pBp5/8/1P5b/P7/7P/7K",
        moves = "f8h8 f8g8 f8e8 f8d8 f8c8 f8f7 f8f6 f8f5 f8f4 f8f3 f8f2 f8f1 b6d8 b6c7 b6a7 b6c5 b6a5 b6d4 b6e3 b6f2 b6g1 h1g2 h1g1 b4b5 a3a4 h2h3",
        mates = { ["f8c8"] = true },
    },
    {
        fen = "r1b2k1r/ppp3p1/3p2Bp/2bP4/8/5q2/PP3PPP/R1B1R1K1",
        moves = "g6e8 g6h7 g6f7 g6h5 g6f5 g6e4 g6d3 g6c2 g6b1 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 c1h6 c1g5 c1f4 c1e3 c1d2 a1b1 g2f3 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "rnb3k1/ppp2rpp/3p4/2b5/2B3Nq/2P4P/P4PP1/RNB1R1K1",
        moves = "g4h6 g4f6 g4e5 g4e3 g4h2 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c4f1 g1h2 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 c1h6 c1g5 c1f4 c1e3 c1a3 c1d2 c1b2 b1a3 b1d2 g2g3 a2a3 a2a4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "5r2/2p3pk/8/1p2p1R1/6P1/1BP1n1K1/1P1r1P2/5R2",
        moves = "g5g7 g5g6 g5h5 g5f5 g5e5 g3h4 g3h3 g3h2 b3g8 b3f7 b3e6 b3d5 b3c4 b3a4 b3c2 b3a2 b3d1 f1h1 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 f2e3 c3c4 f2f3 f2f4",
        mates = { ["f1h1"] = true },
    },
    {
        fen = "8/8/1p5p/pBp2p1k/P1P1bP1P/6K1/8/8",
        moves = "b5e8 b5d7 b5c6 b5a6 g3h3 g3h2 g3f2",
        mates = { ["b5e8"] = true },
    },
    {
        fen = "r2qkb1r/pp1bpp1p/3p2p1/4P1Bn/2B5/2N2Q2/PPn3PP/5KNR",
        moves = "g5e7 g5h6 g5f6 g5h4 g5f4 g5e3 g5d2 g5c1 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 f3f7 f3b7 f3f6 f3c6 f3h5 f3f5 f3d5 f3g4 f3f4 f3e4 f3h3 f3g3 f3e3 f3d3 f3f2 f3e2 f3d1 c3d5 c3b5 c3e4 c3a4 c3e2 c3d1 c3b1 g1h3 g1e2 f1f2 f1e2 e5d6 e5e6 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["c4f7"] = true, ["f3f7"] = true },
    },
    {
        fen = "1r1r2bk/2R3bp/p2p1ppB/8/4P3/2p2N1P/PP3PP1/5RK1",
        moves = "c7c8 c7g7 c7f7 c7e7 c7d7 c7b7 c7a7 c7c6 c7c5 c7c4 c7c3 h6g7 h6g5 h6f4 h6e3 h6d2 h6c1 f3g5 f3e5 f3h4 f3d4 f3h2 f3d2 f3e1 g1h2 g1h1 f1e1 f1d1 f1c1 f1b1 f1a1 b2c3 e4e5 h3h4 g2g3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["h6g7"] = true },
    },
    {
        fen = "r1bkr3/3p2pp/p3Rp2/1pB1p3/4P3/1P3P2/1PP3PP/2KR4",
        moves = "e6e8 e6e7 e6f6 e6d6 e6c6 e6b6 e6a6 e6e5 c5f8 c5e7 c5a7 c5d6 c5b6 c5d4 c5b4 c5e3 c5a3 c5f2 c5g1 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1h1 d1g1 d1f1 d1e1 c1d2 c1b1 f3f4 b3b4 h2h3 g2g3 c2c3 h2h4 g2g4 c2c4",
        mates = { ["c5b6"] = true },
    },
    {
        fen = "b3kb1r/4pppp/8/3NP3/2p1P3/1p4P1/5PBP/3R2K1",
        moves = "d5e7 d5c7 d5f6 d5b6 d5f4 d5b4 d5e3 d5c3 g2h3 g2f3 g2h1 g2f1 g1h1 g1f1 d1d4 d1d3 d1d2 d1f1 d1e1 d1c1 d1b1 d1a1 e5e6 g3g4 h2h3 f2f3 h2h4 f2f4",
        mates = { ["d5c7"] = true },
    },
    {
        fen = "1nkr3r/Q2qppb1/2p4p/1p1P1bp1/NR2p3/P3B3/1PP2PPP/2K3NR",
        moves = "a7b8 a7a8 a7d7 a7c7 a7b7 a7b6 a7a6 a7c5 a7a5 a7d4 b4b5 b4e4 b4d4 b4c4 b4b3 a4b6 a4c5 a4c3 e3b6 e3g5 e3c5 e3f4 e3d4 e3d2 g1h3 g1f3 g1e2 c1d2 c1d1 c1b1 d5c6 d5d6 h2h3 g2g3 f2f3 c2c3 b2b3 h2h4 g2g4 f2f4 c2c4",
        mates = { ["a4b6"] = true },
    },
    {
        fen = "2rq1N1k/pp2N1pn/3p3p/4p3/1PPn4/P2P3P/6P1/5RK1",
        moves = "f8h7 f8d7 f8g6 f8e6 e7g8 e7c8 e7g6 e7c6 e7f5 e7d5 g1h2 g1f2 g1h1 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1e1 f1d1 f1c1 f1b1 f1a1 c4c5 b4b5 h3h4 a3a4 g2g3 g2g4",
        mates = { ["f8g6"] = true },
    },
    {
        fen = "6k1/2p3P1/3p1PK1/8/8/6P1/8/q7",
        moves = "g6h6 g6h5 g6g5 g6f5 f6f7 g3g4",
        mates = { ["f6f7"] = true },
    },
    {
        fen = "5k2/1p5P/2p1KP2/2P5/8/8/8/q7",
        moves = "e6d7 e6d6 e6f5 h7h8 f6f7",
        mates = { ["h7h8"] = true },
    },
    {
        fen = "r1bq1bk1/ppp5/2np1PB1/7p/2P2P2/2B1P1n1/PP6/2KR3R",
        moves = "g6e8 g6h7 g6f7 g6h5 g6f5 g6e4 g6d3 g6c2 g6b1 c3e5 c3a5 c3d4 c3b4 c3d2 c3e1 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 d1d6 d1d5 d1d4 d1d3 d1d2 d1g1 d1f1 d1e1 c1d2 c1c2 c1b1 f6f7 f4f5 c4c5 e3e4 b2b3 a2a3 b2b4 a2a4",
        mates = { ["f6f7"] = true },
    },
    {
        fen = "3r2k1/2P2ppp/q5b1/8/4p3/3pB1P1/2r2PP1/2RR2K1",
        moves = "e3a7 e3h6 e3b6 e3g5 e3c5 e3f4 e3d4 e3d2 g1h2 g1h1 g1f1 d1d3 d1d2 d1f1 d1e1 c1c2 c1b1 c1a1 c7d8 c7c8 g3g4 f2f3 f2f4",
        mates = { ["c7d8"] = true },
    },
    {
        fen = "4r1k1/1b3ppp/1p1rp3/p1p1P3/Q1P1pP1q/B3P3/PP4PP/2R3K1",
        moves = "a4e8 a4d7 a4c6 a4b5 a4a5 a4b4 a4b3 a4c2 a4d1 a3c5 a3b4 g1h1 g1f1 c1c3 c1c2 c1f1 c1e1 c1d1 c1b1 c1a1 e5d6 f4f5 h2h3 g2g3 b2b3 g2g4 b2b4",
        mates = { ["a4e8"] = true },
    },
    {
        fen = "3r1rk1/pp3ppp/2p2q1n/4p1N1/2b4P/5P2/P1QN2P1/3R2K1",
        moves = "g5h7 g5f7 g5e6 g5e4 g5h3 d2e4 d2c4 d2b3 d2f1 d2b1 c2h7 c2g6 c2f5 c2e4 c2c4 c2a4 c2d3 c2c3 c2b3 c2b2 c2c1 c2b1 g1h2 g1f2 g1h1 d1f1 d1e1 d1c1 d1b1 d1a1 h4h5 f3f4 g2g3 a2a3 g2g4 a2a4",
        mates = { ["c2h7"] = true },
    },
    {
        fen = "5r1k/6bn/p2qN3/1pp1np2/8/P2P4/1P4QP/R4R1K",
        moves = "e6f8 e6d8 e6g7 e6c7 e6g5 e6c5 e6f4 e6d4 g2a8 g2g7 g2b7 g2g6 g2c6 g2g5 g2d5 g2g4 g2e4 g2h3 g2g3 g2f3 g2f2 g2e2 g2d2 g2c2 g2g1 h1g1 f1f5 f1f4 f1f3 f1f2 f1g1 f1e1 f1d1 f1c1 f1b1 a1a2 a1e1 a1d1 a1c1 a1b1 d3d4 a3a4 h2h3 b2b3 h2h4 b2b4",
        mates = { ["g2g7"] = true },
    },
    {
        fen = "5k2/1b2r3/ppq3p1/6N1/7Q/2P5/2P1p1PP/2R4K",
        moves = "g5h7 g5f7 g5e6 g5e4 g5h3 g5f3 h4h8 h4h7 h4h6 h4h5 h4g4 h4f4 h4e4 h4d4 h4c4 h4b4 h4a4 h4h3 h4g3 h4f2 h4e1 h1g1 c1g1 c1f1 c1e1 c1d1 c1b1 c1a1 c3c4 h2h3",
        mates = { ["h4h8"] = true },
    },
    {
        fen = "6k1/2B3p1/6K1/p7/Pr2R3/2b5/7P/8",
        moves = "c7d8 c7b8 c7d6 c7b6 c7e5 c7a5 c7f4 c7g3 g6h5 g6g5 g6f5 e4e8 e4e7 e4e6 e4e5 e4h4 e4g4 e4f4 e4d4 e4c4 e4b4 e4e3 e4e2 e4e1 h2h3 h2h4",
        mates = { ["e4e8"] = true },
    },
    {
        fen = "b5k1/6p1/6Pp/3p4/p1nP1P2/1r6/6BP/4R1K1",
        moves = "g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 g1f2 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 e1a1 f4f5 h2h3 h2h4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "3rk3/R4R1p/6p1/8/3p4/P5K1/2pn3P/8",
        moves = "f7f8 f7h7 f7g7 f7e7 f7d7 f7c7 f7b7 f7f6 f7f5 f7f4 f7f3 f7f2 f7f1 a7a8 a7e7 a7d7 a7c7 a7b7 a7a6 a7a5 a7a4 g3h4 g3g4 g3f4 g3h3 g3g2 g3f2 a3a4 h2h3 h2h4",
        mates = { ["a7e7"] = true },
    },
    {
        fen = "2r4Q/1b3k2/p3p1p1/1p1p2q1/8/2N1P3/PPP1Br2/2K4R",
        moves = "h8g8 h8f8 h8e8 h8d8 h8c8 h8h7 h8g7 h8h6 h8f6 h8h5 h8e5 h8h4 h8d4 h8h3 h8h2 c3d5 c3b5 c3e4 c3a4 c3d1 c3b1 e2h5 e2b5 e2g4 e2c4 e2f3 e2d3 e2f1 e2d1 h1h7 h1h6 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 h1d1 c1d2 c1d1 c1b1 b2b3 a2a3 b2b4 a2a4",
        mates = { ["h1h7"] = true },
    },
    {
        fen = "5k2/1q3pbn/pp4p1/2p1p2p/P3P3/2P1BP1P/1P2N1P1/3Q2K1",
        moves = "e3h6 e3g5 e3c5 e3f4 e3d4 e3f2 e3d2 e3c1 e2f4 e2d4 e2g3 e2c1 g1h2 g1f2 g1h1 g1f1 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1b3 d1d2 d1c2 d1f1 d1e1 d1c1 d1b1 d1a1 a4a5 h3h4 f3f4 c3c4 g2g3 b2b3 g2g4 b2b4",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "1k4nr/pp2r3/2nNQ2p/q1p3p1/5p2/1P1P1N2/P1P3PP/R4RK1",
        moves = "e6g8 e6c8 e6f7 e6e7 e6d7 e6h6 e6g6 e6f6 e6f5 e6e5 e6d5 e6g4 e6e4 e6c4 e6h3 e6e3 e6e2 e6e1 d6e8 d6c8 d6f7 d6b7 d6f5 d6b5 d6e4 d6c4 f3g5 f3e5 f3h4 f3d4 f3d2 f3e1 g1f2 g1h1 f1f2 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 d3d4 b3b4 h2h3 g2g3 c2c3 a2a3 h2h4 g2g4 c2c4 a2a4",
        mates = { ["e6c8"] = true },
    },
    {
        fen = "1r5r/1pqbnpk1/p4npp/2P1p1N1/3p4/1Q1P2P1/3NPPBP/RR4K1",
        moves = "g5h7 g5f7 g5e6 g5e4 g5h3 g5f3 b3f7 b3b7 b3e6 b3b6 b3d5 b3b5 b3c4 b3b4 b3a4 b3c3 b3a3 b3c2 b3b2 b3a2 b3d1 g2b7 g2c6 g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 d2e4 d2c4 d2f3 d2f1 g1h1 g1f1 b1b2 b1f1 b1e1 b1d1 b1c1 a1a6 a1a5 a1a4 a1a3 a1a2 c5c6 g3g4 h2h3 f2f3 e2e3 h2h4 f2f4 e2e4",
        mates = { ["b3f7"] = true },
    },
    {
        fen = "7q/1r2pQ2/2p5/p1B1P1pB/3Pk3/2p1b3/P1P3P1/7K",
        moves = "f7g8 f7f8 f7e8 f7h7 f7g7 f7e7 f7g6 f7f6 f7e6 f7f5 f7d5 f7f4 f7c4 f7f3 f7b3 f7f2 f7f1 c5e7 c5a7 c5d6 c5b6 c5b4 c5a3 h1h2 e5e6 d4d5 g2g3 a2a3 g2g4 a2a4",
        mates = { ["f7f3"] = true },
    },
    {
        fen = "r2q3k/ppp1n2p/3bBp2/8/1P2p3/P7/1B1P1PPP/R4RK1",
        moves = "e6g8 e6c8 e6f7 e6d7 e6f5 e6d5 e6g4 e6c4 e6h3 e6b3 e6a2 b2f6 b2e5 b2d4 b2c3 b2c1 g1h1 f1e1 f1d1 f1c1 f1b1 a1a2 a1e1 a1d1 a1c1 a1b1 b4b5 a3a4 h2h3 g2g3 f2f3 d2d3 h2h4 g2g4 f2f4 d2d4",
        mates = { ["b2f6"] = true },
    },
    {
        fen = "8/3r3p/6p1/6K1/pp3B2/k2r1PP1/P1R5/8",
        moves = "g5h6 g5f6 g5h4 g5g4 f4b8 f4c7 f4d6 f4e5 f4e3 f4d2 f4c1 c2c8 c2c7 c2c6 c2c5 c2c4 c2c3 c2h2 c2g2 c2f2 c2e2 c2d2 c2b2 c2c1 g3g4",
        mates = { ["f4c1"] = true },
    },
    {
        fen = "3r2r1/p4kq1/2BB1b1Q/1p4p1/2p3p1/8/PP3PPP/4R1K1",
        moves = "h6h8 h6h7 h6g7 h6g6 h6f6 h6h5 h6g5 h6h4 h6h3 d6f8 d6b8 d6e7 d6c7 d6e5 d6c5 d6f4 d6b4 d6g3 d6a3 c6e8 c6a8 c6d7 c6b7 c6d5 c6b5 c6e4 c6f3 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 e1a1 h2h3 g2g3 f2f3 b2b3 a2a3 h2h4 f2f4 b2b4 a2a4",
        mates = { ["c6d5"] = true },
    },
    {
        fen = "1q4rk/6pp/7N/p2p1p2/3P4/1P2P1P1/P4PKP/8",
        moves = "h6g8 h6f7 h6f5 h6g4 g2h3 g2f3 g2h1 g2g1 g2f1 g3g4 e3e4 b3b4 h2h3 f2f3 a2a3 h2h4 f2f4 a2a4",
        mates = { ["h6f7"] = true },
    },
    {
        fen = "r4rk1/p5p1/6p1/1ppN1qb1/2Q5/8/PPP3P1/1K1R3R",
        moves = "d5e7 d5c7 d5f6 d5b6 d5f4 d5b4 d5e3 d5c3 c4c5 c4b5 c4h4 c4g4 c4f4 c4e4 c4d4 c4b4 c4a4 c4d3 c4c3 c4b3 c4e2 c4f1 h1h8 h1h7 h1h6 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 d1d4 d1d3 d1d2 d1g1 d1f1 d1e1 d1c1 b1a1 g2g3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["d5e7"] = true, ["d5f6"] = true },
    },
    {
        fen = "3qkb1r/1b1pppp1/pp3n2/nN4B1/2r5/P3QNP1/1P2PPB1/R4RK1",
        moves = "g5h6 g5f6 g5h4 g5f4 b5c7 b5a7 b5d6 b5d4 b5c3 f3e5 f3h4 f3d4 f3h2 f3d2 f3e1 e3e7 e3e6 e3b6 e3e5 e3c5 e3f4 e3e4 e3d4 e3d3 e3c3 e3b3 e3d2 e3c1 g2h3 g2h1 f1e1 f1d1 f1c1 f1b1 a1a2 a1e1 a1d1 a1c1 a1b1 g3g4 a3a4 b2b3 b2b4",
        mates = { ["b5d6"] = true },
    },
    {
        fen = "k1r3R1/1p5p/8/5P2/p2B1K2/2P5/5P1P/4r3",
        moves = "g8h8 g8f8 g8e8 g8d8 g8c8 g8g7 g8g6 g8g5 g8g4 g8g3 g8g2 g8g1 f4g5 f4g4 f4g3 f4f3 d4h8 d4g7 d4a7 d4f6 d4b6 d4e5 d4c5 d4e3 f5f6 c3c4 h2h3 f2f3 h2h4",
        mates = { ["g8c8"] = true },
    },
    {
        fen = "6k1/p1RR2pp/1p6/5p2/2p5/Pr4PP/2r5/5K2",
        moves = "d7d8 d7g7 d7f7 d7e7 d7d6 d7d5 d7d4 d7d3 d7d2 d7d1 c7c8 c7b7 c7a7 c7c6 c7c5 c7c4 f1g1 f1e1 h3h4 g3g4 a3a4",
        mates = { ["d7d8"] = true, ["c7c8"] = true },
    },
    {
        fen = "2k5/1pp1R1pp/8/p7/r7/2P2P2/Pr4PP/3R2K1",
        moves = "e7e8 e7g7 e7f7 e7d7 e7c7 e7e6 e7e5 e7e4 e7e3 e7e2 e7e1 g1h1 g1f1 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1f1 d1e1 d1c1 d1b1 d1a1 f3f4 c3c4 h2h3 g2g3 a2a3 h2h4 g2g4",
        mates = { ["e7e8"] = true },
    },
    {
        fen = "2r4r/2Nnb2p/1p1k4/p4R2/8/P7/1P4PP/2R4K",
        moves = "c7e8 c7a8 c7e6 c7a6 c7d5 c7b5 f5f8 f5f7 f5f6 f5h5 f5g5 f5e5 f5d5 f5c5 f5b5 f5a5 f5f4 f5f3 f5f2 f5f1 h1g1 c1c6 c1c5 c1c4 c1c3 c1c2 c1g1 c1f1 c1e1 c1d1 c1b1 c1a1 a3a4 h2h3 g2g3 b2b3 h2h4 g2g4 b2b4",
        mates = { ["f5d5"] = true },
    },
    {
        fen = "1r2r1k1/p1p2pp1/1p4np/1Pq5/2P3n1/P1Q2B2/1B3PPP/5RK1",
        moves = "f3a8 f3b7 f3c6 f3d5 f3g4 f3e4 f3e2 f3d1 c3g7 c3f6 c3e5 c3a5 c3d4 c3b4 c3e3 c3d3 c3b3 c3d2 c3c2 c3e1 c3c1 b2c1 b2a1 g1h1 f1e1 f1d1 f1c1 f1b1 f1a1 a3a4 h2h3 g2g3 h2h4",
        mates = { ["c3g7"] = true },
    },
    {
        fen = "2kr4/pp4p1/5p2/5P1p/4QPn1/1P1p4/P2q2B1/1K5R",
        moves = "e4e8 e4e7 e4b7 e4e6 e4c6 e4e5 e4d5 e4d4 e4c4 e4b4 e4a4 e4f3 e4e3 e4d3 e4e2 e4e1 g2h3 g2f3 g2f1 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 h1d1 h1c1 b1a1 b3b4 a2a3 a2a4",
        mates = { ["e4b7"] = true },
    },
    {
        fen = "2r1k2r/pQ3ppp/2p1bn2/2Bpq3/8/8/P1P2PPP/1N3RK1",
        moves = "b7c8 b7b8 b7a8 b7f7 b7e7 b7d7 b7c7 b7a7 b7c6 b7b6 b7a6 b7b5 b7b4 b7b3 b7b2 c5f8 c5e7 c5a7 c5d6 c5b6 c5d4 c5b4 c5e3 c5a3 g1h1 f1e1 f1d1 f1c1 b1c3 b1a3 b1d2 h2h3 g2g3 f2f3 c2c3 a2a3 h2h4 g2g4 f2f4 c2c4 a2a4",
        mates = { ["b7e7"] = true },
    },
    {
        fen = "8/8/2Q4p/4P1bk/1p1P2p1/4P1q1/6N1/6K1",
        moves = "c6e8 c6c8 c6a8 c6d7 c6c7 c6b7 c6h6 c6g6 c6f6 c6e6 c6d6 c6b6 c6a6 c6d5 c6c5 c6b5 c6e4 c6c4 c6a4 c6f3 c6c3 c6c2 c6c1 g1h1 g1f1 e5e6 d4d5 e3e4",
        mates = { ["c6e8"] = true },
    },
    {
        fen = "k7/P4pp1/4p2p/4P3/3B4/3B4/3r2PK/8",
        moves = "d4b6 d4c5 d4e3 d4c3 d4f2 d4b2 d4g1 d4a1 d3h7 d3g6 d3a6 d3f5 d3b5 d3e4 d3c4 d3e2 d3c2 d3f1 d3b1 h2h3 h2g3 h2h1 h2g1",
        mates = { ["d3e4"] = true },
    },
    {
        fen = "2kr3r/p1pn1ppp/2p5/8/3p1b2/5P1P/P3BPP1/RR4K1",
        moves = "e2a6 e2b5 e2c4 e2d3 e2f1 e2d1 g1h1 g1f1 b1b8 b1b7 b1b6 b1b5 b1b4 b1b3 b1b2 b1f1 b1e1 b1d1 b1c1 h3h4 g2g3 a2a3 g2g4 a2a4",
        mates = { ["e2a6"] = true },
    },
    {
        fen = "r1bq1b1r/pp1k2pp/3p1n2/3N1P2/3p1B2/2p2Q2/PP3PPP/2K2BNR",
        moves = "d5e7 d5c7 d5f6 d5b6 d5b4 d5e3 d5c3 f4h6 f4d6 f4g5 f4e5 f4g3 f4e3 f4d2 f3h5 f3g4 f3e4 f3h3 f3g3 f3e3 f3d3 f3c3 f3e2 f3d1 g1h3 g1e2 f1a6 f1b5 f1c4 f1d3 f1e2 c1c2 c1d1 c1b1 b2c3 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["f1b5"] = true },
    },
    {
        fen = "r6r/pp3B1p/1b3p2/5b2/1P3P1k/2P1P1nP/P7/2KR2NR",
        moves = "f7g8 f7e8 f7g6 f7e6 f7h5 f7d5 f7c4 f7b3 h1h2 g1f3 g1e2 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1f1 d1e1 c1d2 c1b2 b4b5 e3e4 c3c4 a2a3 a2a4",
        mates = { ["g1f3"] = true },
    },
    {
        fen = "6nk/r1p1p1bp/p6N/3n4/3P4/q3B3/PpP3PP/1K1R3R",
        moves = "h6g8 h6f7 h6f5 h6g4 e3g5 e3f4 e3f2 e3d2 e3g1 e3c1 h1g1 h1f1 h1e1 d1d3 d1d2 d1g1 d1f1 d1e1 d1c1 h2h3 g2g3 c2c3 h2h4 g2g4 c2c4",
        mates = { ["h6f7"] = true },
    },
    {
        fen = "r2qkb1r/1bp1np2/p2p3p/1p1N4/4PP2/1n2B1R1/PPPQ2P1/1K1R2N1",
        moves = "d5e7 d5c7 d5f6 d5b6 d5b4 d5c3 g3g8 g3g7 g3g6 g3g5 g3g4 g3h3 g3f3 e3a7 e3b6 e3c5 e3d4 e3f2 d2a5 d2d4 d2b4 d2d3 d2c3 d2f2 d2e2 d2e1 d2c1 g1h3 g1f3 g1e2 d1f1 d1e1 d1c1 c2b3 a2b3 f4f5 e4e5 c2c3 a2a3 c2c4 a2a4",
        mates = { ["d5f6"] = true },
    },
    {
        fen = "1k6/1P6/1KP5/4p3/4P3/8/2P5/5q2",
        moves = "b6c5 b6a5 c6c7 c2c3 c2c4",
        mates = { ["c6c7"] = true },
    },
    {
        fen = "2r3k1/1P3ppp/4p3/8/1n6/8/3P1PPP/6K1",
        moves = "g1h1 g1f1 b7c8 b7b8 h2h3 g2g3 f2f3 d2d3 h2h4 g2g4 f2f4 d2d4",
        mates = { ["b7c8"] = true },
    },
    {
        fen = "8/pR1R4/2p5/2k5/2n2b2/P5rP/1PK5/8",
        moves = "d7d8 d7h7 d7g7 d7f7 d7e7 d7c7 d7d6 d7d5 d7d4 d7d3 d7d2 d7d1 b7b8 b7c7 b7a7 b7b6 b7b5 b7b4 b7b3 c2d1 c2b1 h3h4 a3a4 b2b3 b2b4",
        mates = { ["b2b4"] = true },
    },
    {
        fen = "3rk2r/ppB1Pp1p/n1b2p2/8/8/5N2/Pq2PKPP/5B1R",
        moves = "c7d8 c7b8 c7d6 c7b6 c7e5 c7a5 c7f4 c7g3 f3g5 f3e5 f3h4 f3d4 f3d2 f3g1 f3e1 f2g3 f2e3 f2g1 f2e1 h1g1 e7d8 h2h3 g2g3 a2a3 h2h4 g2g4 a2a4",
        mates = { ["e7d8"] = true },
    },
    {
        fen = "r1bkr2Q/pppp1pp1/3b1q1n/3P4/8/2N2N2/PPB2PPP/4RK1R",
        moves = "h8g8 h8f8 h8e8 h8h7 h8g7 h8h6 f3g5 f3e5 f3h4 f3d4 f3d2 f3g1 c3b5 c3e4 c3a4 c3e2 c3d1 c3b1 c2h7 c2g6 c2f5 c2e4 c2a4 c2d3 c2b3 c2d1 c2b1 h1g1 f1g1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1d1 e1c1 e1b1 e1a1 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["h8e8"] = true, ["e1e8"] = true },
    },
    {
        fen = "r1bqk2r/pppp1pp1/2n4p/4p2Q/2B1n2b/2PP4/PP4PP/RNB2K1R",
        moves = "h5f7 h5h6 h5g6 h5g5 h5f5 h5e5 h5h4 h5g4 h5f3 h5e2 h5d1 c4f7 c4e6 c4a6 c4d5 c4b5 c4b3 h1g1 f1e2 f1g1 c1h6 c1g5 c1f4 c1e3 c1d2 b1a3 b1d2 d3e4 d3d4 h2h3 g2g3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["h5f7"] = true },
    },
    {
        fen = "4rr1k/p4p1p/2p1qP2/2n1p3/3p4/2N1PR2/PPP3QP/3R2K1",
        moves = "f3f5 f3f4 f3h3 f3g3 f3f2 f3f1 c3d5 c3b5 c3e4 c3a4 c3e2 c3b1 g2g8 g2g7 g2g6 g2g5 g2g4 g2h3 g2g3 g2f2 g2e2 g2d2 g2h1 g2f1 g1f2 g1h1 g1f1 d1d4 d1d3 d1d2 d1f1 d1e1 d1c1 d1b1 d1a1 e3d4 e3e4 h2h3 b2b3 a2a3 h2h4 b2b4 a2a4",
        mates = { ["g2g7"] = true },
    },
    {
        fen = "8/1Q4pp/8/3p4/2kp4/P5P1/2P2q1P/3K4",
        moves = "b7c8 b7b8 b7a8 b7g7 b7f7 b7e7 b7d7 b7c7 b7a7 b7c6 b7b6 b7a6 b7d5 b7b5 b7b4 b7b3 b7b2 b7b1 d1c1 g3g4 a3a4 h2h3 c2c3 h2h4",
        mates = { ["b7c6"] = true, ["b7b4"] = true },
    },
    {
        fen = "3r1k2/4r1p1/8/5p2/2B1p1p1/8/1b4K1/7R",
        moves = "c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c4a2 c4f1 g2g3 g2h2 g2f2 g2g1 g2f1 h1h8 h1h7 h1h6 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 h1d1 h1c1 h1b1 h1a1",
        mates = { ["h1h8"] = true },
    },
    {
        fen = "8/R7/6kp/4B3/6Pb/p7/3r1PK1/8",
        moves = "a7a8 a7h7 a7g7 a7f7 a7e7 a7d7 a7c7 a7b7 a7a6 a7a5 a7a4 a7a3 e5h8 e5b8 e5g7 e5c7 e5f6 e5d6 e5f4 e5d4 e5g3 e5c3 e5h2 e5b2 e5a1 g2h3 g2f3 g2h2 g2h1 g2g1 g2f1 g4g5",
        mates = { ["a7g7"] = true },
    },
    {
        fen = "r3kr2/pp4pp/8/3Q4/3p4/8/PP1N1PPP/R3q1K1",
        moves = "d2f1 a1e1",
        mates = { ["a1e1"] = true },
    },
    {
        fen = "8/p1R3Rp/3k1p2/4bP1r/4P3/8/r7/5K2",
        moves = "g7g8 g7h7 g7f7 g7e7 g7d7 g7g6 g7g5 g7g4 g7g3 g7g2 g7g1 c7c8 c7f7 c7e7 c7d7 c7b7 c7a7 c7c6 c7c5 c7c4 c7c3 c7c2 c7c1 f1g1 f1e1",
        mates = { ["g7d7"] = true },
    },
    {
        fen = "7k/p6p/2pp2p1/1p4q1/1P1pP3/1B1Pb2P/P1P3P1/5Q1K",
        moves = "b3g8 b3f7 b3e6 b3d5 b3c4 b3a4 h1h2 f1f8 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1e2 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 e4e5 h3h4 g2g3 c2c3 a2a3 g2g4 c2c4 a2a4",
        mates = { ["f1f8"] = true },
    },
    {
        fen = "2kr3r/pppb2pp/B4q2/4b1p1/8/5Q2/PPP2PPP/2KRR3",
        moves = "a6b7 a6b5 a6c4 a6d3 a6e2 a6f1 f3b7 f3f6 f3c6 f3h5 f3f5 f3d5 f3g4 f3f4 f3e4 f3h3 f3g3 f3e3 f3d3 f3c3 f3b3 f3a3 f3e2 e1e5 e1e4 e1e3 e1e2 e1h1 e1g1 e1f1 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 c1d2 c1b1 h2h3 g2g3 c2c3 b2b3 a2a3 h2h4 g2g4 c2c4 b2b4 a2a4",
        mates = { ["f3b7"] = true },
    },
    {
        fen = "8/1p4pp/8/4Nk2/3qbP2/6K1/Q5PP/8",
        moves = "e5f7 e5d7 e5g6 e5c6 e5g4 e5c4 e5f3 e5d3 g3h4 g3h3 a2g8 a2a8 a2f7 a2a7 a2e6 a2a6 a2d5 a2a5 a2c4 a2a4 a2b3 a2a3 a2f2 a2e2 a2d2 a2c2 a2b2 a2b1 a2a1 h2h3 h2h4",
        mates = { ["a2f7"] = true },
    },
    {
        fen = "q3kr2/4b2p/2p1Q1p1/2PpNn2/3P4/2N5/5PPP/6K1",
        moves = "e6g8 e6c8 e6f7 e6e7 e6d7 e6g6 e6f6 e6d6 e6c6 e6f5 e6d5 e5f7 e5d7 e5g6 e5c6 e5g4 e5c4 e5f3 e5d3 c3d5 c3b5 c3e4 c3a4 c3e2 c3a2 c3d1 c3b1 g1h1 g1f1 h2h3 g2g3 f2f3 h2h4 g2g4 f2f4",
        mates = { ["e6d7"] = true },
    },
    {
        fen = "r1b1Nk2/pp2np2/6p1/q3rpP1/3p2P1/BP5R/P6P/R5K1",
        moves = "e8g7 e8c7 e8f6 e8d6 h3h8 h3h7 h3h6 h3h5 h3h4 h3g3 h3f3 h3e3 h3d3 h3c3 a3e7 a3d6 a3c5 a3b4 a3b2 a3c1 g1g2 g1f2 g1h1 g1f1 a1f1 a1e1 a1d1 a1c1 a1b1 g4f5 b3b4",
        mates = { ["h3h8"] = true },
    },
    {
        fen = "8/1R3p2/2rk2p1/2Np2P1/3Pp3/2P1r3/2K5/8",
        moves = "b7b8 b7f7 b7e7 b7d7 b7c7 b7a7 b7b6 b7b5 b7b4 b7b3 b7b2 b7b1 c5d7 c5e6 c5a6 c5e4 c5a4 c5d3 c5b3 c2b3 c2d2 c2b2 c2d1 c2c1 c2b1 c3c4",
        mates = { ["b7d7"] = true },
    },
    {
        fen = "r5nr/1p3pp1/p2q1k1p/2p1pN2/b3P2P/2P5/P1P2PP1/3R1RK1",
        moves = "f5g7 f5e7 f5h6 f5d6 f5d4 f5g3 f5e3 g1h2 g1h1 f1e1 d1d6 d1d5 d1d4 d1d3 d1d2 d1e1 d1c1 d1b1 d1a1 h4h5 c3c4 g2g3 f2f3 a2a3 g2g4 f2f4",
        mates = { ["d1d6"] = true },
    },
    {
        fen = "r1b3r1/5p1k/ppq1pp2/3p4/5PQ1/1P2bR2/P1PN2PP/R6K",
        moves = "g4g8 g4g7 g4g6 g4e6 g4h5 g4g5 g4f5 g4h4 g4h3 g4g3 f3h3 f3g3 f3e3 f3f2 f3f1 d2e4 d2c4 d2f1 d2b1 a1g1 a1f1 a1e1 a1d1 a1c1 a1b1 f4f5 b3b4 h2h3 g2g3 c2c3 a2a3 h2h4 c2c4 a2a4",
        mates = { ["f3h3"] = true },
    },
    {
        fen = "7k/4B2P/2q1p1p1/1p2n3/1P2P3/2p5/7R/3K4",
        moves = "e7f8 e7d8 e7f6 e7d6 e7g5 e7c5 e7h4 h2h6 h2h5 h2h4 h2h3 h2g2 h2f2 h2e2 h2d2 h2c2 h2b2 h2a2 h2h1 d1e2 d1c2 d1e1 d1c1",
        mates = { ["e7f6"] = true },
    },
    {
        fen = "2kr2r1/p2n1p2/1p2bn2/2pp3p/1P2pB2/2P4P/PKP2PP1/2NR1B1R",
        moves = "f4b8 f4c7 f4h6 f4d6 f4g5 f4e5 f4g3 f4e3 f4h2 f4d2 b2b3 b2a3 b2b1 b2a1 h1h2 h1g1 f1a6 f1b5 f1c4 f1d3 f1e2 d1d5 d1d4 d1d3 d1d2 d1e1 c1d3 c1b3 c1e2 b4c5 b4b5 h3h4 c3c4 g2g3 f2f3 a2a3 g2g4 a2a4",
        mates = { ["f1a6"] = true },
    },
    {
        fen = "8/1p6/b1pB1p1k/2P2B1p/6PP/2b2K2/8/8",
        moves = "d6f8 d6b8 d6e7 d6c7 d6e5 d6f4 d6g3 d6h2 f5c8 f5h7 f5d7 f5g6 f5e6 f5e4 f5d3 f5c2 f5b1 f3f4 f3e4 f3g3 f3e3 f3g2 f3f2 g4h5 g4g5",
        mates = { ["d6f8"] = true },
    },
    {
        fen = "8/1p2nppp/p2rk3/4p3/N3P3/4P3/PP4PP/5RK1",
        moves = "a4b6 a4c5 a4c3 g1f2 g1h1 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1e1 f1d1 f1c1 f1b1 f1a1 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4",
        mates = { ["a4c5"] = true },
    },
    {
        fen = "r4rk1/pp3pp1/1b6/3N4/1P1np3/6P1/P1P2PB1/3K2NR",
        moves = "d5e7 d5c7 d5f6 d5b6 d5f4 d5e3 d5c3 g2e4 g2h3 g2f3 g2f1 h1h8 h1h7 h1h6 h1h5 h1h4 h1h3 h1h2 g1h3 g1f3 g1e2 d1d2 d1e1 d1c1 b4b5 g3g4 f2f3 c2c3 a2a3 f2f4 c2c4 a2a4",
        mates = { ["d5e7"] = true },
    },
    {
        fen = "r2qr3/1pp1bppp/p1bk4/3np3/6QP/2N5/PPP2PP1/R1B1R1K1",
        moves = "g4c8 g4g7 g4d7 g4g6 g4e6 g4h5 g4g5 g4f5 g4f4 g4e4 g4d4 g4c4 g4b4 g4a4 g4h3 g4g3 g4f3 g4e2 g4d1 c3d5 c3b5 c3e4 c3a4 c3e2 c3d1 c3b1 g1h2 g1h1 g1f1 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 c1h6 c1g5 c1f4 c1e3 c1d2 a1b1 h4h5 g2g3 f2f3 b2b3 a2a3 f2f4 b2b4 a2a4",
        mates = { ["c3e4"] = true },
    },
    {
        fen = "2r2rk1/pb2qppp/1p2p3/3nP3/2pP4/2PQ1N2/P1B2PPP/2RR2K1",
        moves = "f3g5 f3h4 f3d2 f3e1 d3h7 d3g6 d3f5 d3e4 d3c4 d3e3 d3e2 d3d2 d3f1 c2a4 c2b3 c2b1 g1h1 g1f1 d1d2 d1f1 d1e1 c1b1 c1a1 h2h3 g2g3 a2a3 h2h4 g2g4 a2a4",
        mates = { ["d3h7"] = true },
    },
    {
        fen = "r2r3k/1p4p1/p3p2p/8/P3Q3/2q5/5PPP/1B2nR1K",
        moves = "e4h7 e4b7 e4g6 e4e6 e4c6 e4f5 e4e5 e4d5 e4h4 e4g4 e4f4 e4d4 e4c4 e4b4 e4f3 e4e3 e4d3 e4e2 e4c2 e4e1 h1g1 f1g1 f1e1 b1d3 b1c2 b1a2 a4a5 h2h3 g2g3 f2f3 h2h4 g2g4 f2f4",
        mates = { ["e4h7"] = true },
    },
    {
        fen = "r4rk1/2p4p/1p1p4/p2P4/P1PQPp2/5qP1/1BP4P/6K1",
        moves = "d4h8 d4g7 d4f6 d4b6 d4e5 d4c5 d4e3 d4d3 d4c3 d4f2 d4d2 d4d1 b2c3 b2a3 b2c1 b2a1 g3f4 e4e5 c4c5 g3g4 h2h3 c2c3 h2h4",
        mates = { ["d4g7"] = true },
    },
    {
        fen = "1r3rk1/pb4p1/1p1b3p/2pN4/4P3/Pq6/1B3PQp/R4R1K",
        moves = "d5e7 d5c7 d5f6 d5b6 d5f4 d5b4 d5e3 d5c3 g2g7 g2g6 g2g5 g2g4 g2h3 g2g3 g2f3 g2h2 g2g1 b2g7 b2f6 b2e5 b2d4 b2c3 b2c1 f1g1 f1e1 f1d1 f1c1 f1b1 a1a2 a1e1 a1d1 a1c1 a1b1 e4e5 a3a4 f2f3 f2f4",
        mates = { ["g2g7"] = true },
    },
    {
        fen = "4r2k/6pp/5p2/8/2PP4/3q1N2/6PP/4R1K1",
        moves = "f3g5 f3e5 f3h4 f3d2 g1f2 g1h1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 e1a1 d4d5 c4c5 h2h3 g2g3 h2h4 g2g4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "r1b2knr/ppp2ppp/3b4/1B6/3P4/2N2P1q/PPP2K1P/R1BQR3",
        moves = "b5e8 b5d7 b5c6 b5a6 b5c4 b5a4 b5d3 b5e2 b5f1 c3d5 c3e4 c3a4 c3e2 c3b1 f2e3 f2e2 f2g1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1h1 e1g1 e1f1 d1d3 d1e2 d1d2 c1h6 c1g5 c1f4 c1e3 c1d2 a1b1 d4d5 f3f4 b2b3 a2a3 b2b4 a2a4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "2k1r3/ppp2q1p/2b1RPp1/2b5/2B3Q1/8/PPpr2PP/5R1K",
        moves = "e6e8 e6e7 e6d6 e6c6 e6e5 e6e4 e6e3 e6e2 e6e1 g4g6 g4h5 g4g5 g4f5 g4h4 g4f4 g4e4 g4d4 g4h3 g4g3 g4f3 g4e2 g4d1 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 f1f5 f1f4 f1f3 f1f2 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 h2h3 b2b3 a2a3 h2h4 b2b4 a2a4",
        mates = { ["e6e8"] = true },
    },
    {
        fen = "6r1/1p6/1Rb5/8/3p4/p1kP2P1/2P1K3/1B6",
        moves = "b6b7 b6c6 b6a6 b6b5 b6b4 b6b3 b6b2 e2f2 e2f1 e2e1 e2d1 b1a2 g3g4",
        mates = { ["b6b3"] = true },
    },
    {
        fen = "2k5/2P5/1PPK4/8/8/8/8/7q",
        moves = "d6e7 d6e6 d6e5 d6c5 b6b7",
        mates = { ["b6b7"] = true },
    },
    {
        fen = "7k/5P2/1r6/5BK1/8/8/8/8",
        moves = "g5h5 g5h4 g5g4 g5f4 f5c8 f5h7 f5d7 f5g6 f5e6 f5g4 f5e4 f5h3 f5d3 f5c2 f5b1 f7f8",
        mates = { ["f7f8"] = true },
    },
    {
        fen = "4r3/pp1R4/1kp3p1/6P1/PPB5/4p3/1b6/3K4",
        moves = "d7d8 d7h7 d7g7 d7f7 d7e7 d7c7 d7b7 d7d6 d7d5 d7d4 d7d3 d7d2 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c4a2 c4f1 d1e2 d1c2 d1e1 b4b5 a4a5",
        mates = { ["a4a5"] = true },
    },
    {
        fen = "6rk/pp2b2P/8/3B4/2P5/1K4P1/PP2Pn2/2q3r1",
        moves = "d5g8 d5f7 d5b7 d5e6 d5c6 d5e4 d5f3 d5g2 d5h1 b3a4 h7g8 c4c5 g3g4 e2e3 a2a3 e2e4 a2a4",
        mates = { ["h7g8"] = true },
    },
    {
        fen = "5k1r/ppq2pp1/8/1B5p/4Q1n1/1PP1bN2/P7/R4K2",
        moves = "b5e8 b5d7 b5c6 b5a6 b5c4 b5a4 b5d3 b5e2 e4e8 e4h7 e4e7 e4b7 e4g6 e4e6 e4c6 e4f5 e4e5 e4d5 e4g4 e4f4 e4d4 e4c4 e4b4 e4a4 e4e3 e4d3 e4c2 e4b1 f3g5 f3e5 f3h4 f3d4 f3h2 f3d2 f3g1 f3e1 f1g2 f1e2 f1e1 a1e1 a1d1 a1c1 a1b1 c3c4 b3b4 a2a3 a2a4",
        mates = { ["e4e8"] = true },
    },
    {
        fen = "r4r1k/ppp3pp/2nq1p2/2b2P2/2b1p1QB/2PP2RP/PP3P1K/RN6",
        moves = "h4f6 h4g5 g4g7 g4g6 g4h5 g4g5 g4f4 g4e4 g4f3 g4e2 g4d1 h2g2 h2h1 h2g1 b1a3 b1d2 d3e4 d3c4 d3d4 f2f3 b2b3 a2a3 f2f4 b2b4 a2a4",
        mates = { ["g4g7"] = true },
    },
    {
        fen = "2rq1rk1/4bppp/p1n1p3/1p6/8/3QBb2/P1B2PPP/R4RK1",
        moves = "e3a7 e3h6 e3b6 e3g5 e3c5 e3f4 e3d4 e3d2 e3c1 d3d8 d3h7 d3d7 d3g6 d3d6 d3f5 d3d5 d3b5 d3e4 d3d4 d3c4 d3c3 d3b3 d3a3 d3e2 d3d2 d3d1 c2a4 c2b3 c2d1 c2b1 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 g2f3 h2h3 g2g3 a2a3 h2h4 g2g4 a2a4",
        mates = { ["d3h7"] = true },
    },
    {
        fen = "r3brk1/1p6/p3pq1Q/3p4/2p1nPP1/2P1PN2/PPB3P1/2K4R",
        moves = "h6h8 h6f8 h6h7 h6g7 h6g6 h6f6 h6h5 h6g5 h6h4 h6h3 h6h2 f3g5 f3e5 f3h4 f3d4 f3h2 f3d2 f3g1 f3e1 c2e4 c2a4 c2d3 c2b3 c2d1 c2b1 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 h1d1 c1d1 c1b1 g4g5 f4f5 g2g3 b2b3 a2a3 b2b4 a2a4",
        mates = { ["h6h7"] = true },
    },
    {
        fen = "r2q2kr/3n3p/p3b2B/1p4b1/4p3/1B6/PPP2PPP/R3R1K1",
        moves = "h6f8 h6g7 h6g5 b3e6 b3d5 b3c4 b3a4 g1h1 g1f1 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 a1d1 a1c1 a1b1 h2h3 g2g3 f2f3 c2c3 a2a3 h2h4 g2g4 f2f4 c2c4 a2a4",
        mates = { ["b3e6"] = true },
    },
    {
        fen = "r1b1kb1r/pppp1ppp/2N5/4P3/2B4q/8/PPP3PP/RNBn1RK1",
        moves = "c6d8 c6b8 c6e7 c6a7 c6a5 c6d4 c6b4 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 g1h1 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1e1 f1d1 c1h6 c1g5 c1f4 c1e3 c1d2 b1c3 b1a3 b1d2 e5e6 h2h3 g2g3 c2c3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["c4f7"] = true },
    },
    {
        fen = "2kr1b1r/p2n1ppp/1p6/1BpP4/3nN3/6B1/P4PPP/1RR3K1",
        moves = "b5d7 b5c6 b5a6 b5c4 b5a4 b5d3 b5e2 b5f1 e4f6 e4d6 e4g5 e4c5 e4c3 e4d2 g3b8 g3c7 g3d6 g3e5 g3h4 g3f4 g1h1 g1f1 c1c5 c1c4 c1c3 c1c2 c1f1 c1e1 c1d1 b1b4 b1b3 b1b2 b1a1 d5d6 h2h3 f2f3 a2a3 h2h4 f2f4 a2a4",
        mates = { ["b5a6"] = true },
    },
    {
        fen = "r1bqr1nk/pp3pbp/2n3p1/2p1p1N1/2PpP3/3P2P1/PPQN1PBP/R1B2RK1",
        moves = "g5h7 g5f7 g5e6 g5h3 g5f3 g2h3 g2f3 g2h1 d2f3 d2b3 d2b1 c2a4 c2c3 c2b3 c2d1 c2b1 g1h1 f1e1 f1d1 a1b1 g3g4 h2h3 f2f3 b2b3 a2a3 h2h4 f2f4 b2b4 a2a4",
        mates = { ["g5f7"] = true },
    },
    {
        fen = "r1b2r1k/ppp3pp/2nb4/4q1BQ/2B1p2N/2P5/P1P2PPP/R4RK1",
        moves = "h5e8 h5h7 h5f7 h5h6 h5g6 h5g4 h5f3 h5e2 h5d1 g5d8 g5e7 g5h6 g5f6 g5f4 g5e3 g5d2 g5c1 h4g6 h4f5 h4f3 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 h2h3 g2g3 f2f3 a2a3 g2g4 f2f4 a2a4",
        mates = { ["h4g6"] = true },
    },
    {
        fen = "2kr1b1r/1p1b1ppp/p3pn2/qNp1B3/2B5/1P2PN2/3P1PPP/3Q1RK1",
        moves = "e5b8 e5c7 e5f6 e5d6 e5f4 e5d4 e5g3 e5c3 e5b2 e5a1 b5c7 b5a7 b5d6 b5d4 b5c3 b5a3 c4e6 c4d5 c4d3 c4e2 f3g5 f3h4 f3d4 f3e1 g1h1 f1e1 d1e2 d1c2 d1e1 d1c1 d1b1 d1a1 e3e4 b3b4 h2h3 g2g3 d2d3 h2h4 g2g4 d2d4",
        mates = { ["b5a7"] = true },
    },
    {
        fen = "rn2r1k1/5ppp/b1p5/3p4/pp1P1PPn/4R2P/PPP1N3/2K2B1R",
        moves = "e3e8 e3e7 e3e6 e3e5 e3e4 e3g3 e3f3 e3d3 e3c3 e3b3 e3a3 e2g3 e2c3 e2g1 h1h2 h1g1 f1g2 c1d2 c1d1 c1b1 g4g5 f4f5 c2c3 b2b3 a2a3 c2c4",
        mates = { ["e3e8"] = true },
    },
    {
        fen = "8/1p3p2/2p5/r1P1p3/2PpPk2/5P2/5K2/6R1",
        moves = "f2g2 f2e2 f2f1 f2e1 g1g8 g1g7 g1g6 g1g5 g1g4 g1g3 g1g2 g1h1 g1f1 g1e1 g1d1 g1c1 g1b1 g1a1",
        mates = { ["g1g4"] = true },
    },
    {
        fen = "r4b1k/2p4n/p2p1N1p/1p6/2nr1P1P/7B/PPP5/2KR2R1",
        moves = "f6g8 f6e8 f6h7 f6d7 f6h5 f6d5 f6g4 f6e4 h3c8 h3d7 h3e6 h3f5 h3g4 h3g2 h3f1 g1g8 g1g7 g1g6 g1g5 g1g4 g1g3 g1g2 g1h1 g1f1 g1e1 d1d4 d1d3 d1d2 d1f1 d1e1 c1b1 h4h5 f4f5 c2c3 b2b3 a2a3 b2b4 a2a4",
        mates = { ["g1g8"] = true },
    },
    {
        fen = "5k2/2R2pp1/2p3b1/1pr4p/4P2P/R1r2BP1/P4PK1/8",
        moves = "c7c8 c7f7 c7e7 c7d7 c7b7 c7a7 c7c6 f3h5 f3g4 f3e2 f3d1 a3a8 a3a7 a3a6 a3a5 a3a4 a3c3 a3b3 g2h3 g2h2 g2h1 g2g1 g2f1 e4e5 g3g4",
        mates = { ["a3a8"] = true },
    },
    {
        fen = "6k1/1p3pp1/p6p/3n4/1PQP4/P2B1qP1/1K5P/8",
        moves = "c4c8 c4c7 c4c6 c4a6 c4d5 c4c5 c4b5 c4c3 c4b3 c4c2 c4a2 c4c1 d3h7 d3g6 d3f5 d3e4 d3e2 d3c2 d3f1 d3b1 b2b3 b2c2 b2a2 b2c1 b2b1 b2a1 b4b5 g3g4 a3a4 h2h3 h2h4",
        mates = { ["c4c8"] = true },
    },
    {
        fen = "2kr3r/1pp1p1b1/p5p1/3pB3/q7/P1QP1n1P/1P3PP1/2KRR3",
        moves = "e5g7 e5c7 e5f6 e5d6 e5f4 e5d4 e5g3 e5h2 c3c7 c3c6 c3c5 c3a5 c3d4 c3c4 c3b4 c3b3 c3d2 c3c2 e1e4 e1e3 e1e2 e1h1 e1g1 e1f1 d1d2 c1b1 g2f3 h3h4 d3d4 g2g3 b2b3 g2g4 b2b4",
        mates = { ["c3c7"] = true },
    },
    {
        fen = "3r1r1k/pp2np1p/2q5/3p2QN/8/8/PPP2PPP/3R2K1",
        moves = "h5g7 h5f6 h5f4 h5g3 g5g8 g5g7 g5e7 g5h6 g5g6 g5f6 g5f5 g5e5 g5d5 g5h4 g5g4 g5f4 g5g3 g5e3 g5d2 g5c1 g1h1 g1f1 d1d5 d1d4 d1d3 d1d2 d1f1 d1e1 d1c1 d1b1 d1a1 h2h3 g2g3 f2f3 c2c3 b2b3 a2a3 h2h4 g2g4 f2f4 c2c4 b2b4 a2a4",
        mates = { ["g5g7"] = true },
    },
    {
        fen = "5rk1/R3bppp/1pp5/2q5/3r1P2/2nQ1N2/6PP/1B5K",
        moves = "a7a8 a7e7 a7d7 a7c7 a7b7 a7a6 a7a5 a7a4 a7a3 a7a2 a7a1 f3g5 f3e5 f3h4 f3d4 f3d2 f3g1 f3e1 d3h7 d3g6 d3a6 d3f5 d3b5 d3e4 d3d4 d3c4 d3e3 d3c3 d3e2 d3d2 d3c2 d3f1 d3d1 h1g1 b1c2 b1a2 f4f5 h2h3 g2g3 h2h4 g2g4",
        mates = { ["d3h7"] = true },
    },
    {
        fen = "r1b2k1r/5ppp/4p3/2q1P3/B1P2P2/4n3/PP4PP/R2Q1R1K",
        moves = "a4e8 a4d7 a4c6 a4b5 a4b3 a4c2 h1g1 f1f3 f1f2 f1g1 f1e1 d1d8 d1d7 d1d6 d1h5 d1d5 d1g4 d1d4 d1f3 d1d3 d1b3 d1e2 d1d2 d1c2 d1e1 d1c1 d1b1 a1c1 a1b1 f4f5 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "7k/pp4b1/4q3/7p/PP6/K1P3Q1/3rr3/6R1",
        moves = "g3b8 g3g7 g3c7 g3g6 g3d6 g3g5 g3e5 g3h4 g3g4 g3f4 g3h3 g3f3 g3e3 g3d3 g3h2 g3g2 g3f2 g3e1 g1g2 g1h1 g1f1 g1e1 g1d1 g1c1 g1b1 g1a1 b4b5 a4a5 c3c4",
        mates = { ["g3g7"] = true },
    },
    {
        fen = "2kr1r2/p1pq2pp/1p2pn2/8/5P2/2bP1Q2/P4NPP/1RB2RK1",
        moves = "f3a8 f3b7 f3c6 f3h5 f3d5 f3g4 f3e4 f3h3 f3g3 f3e3 f3e2 f3d1 f2g4 f2e4 f2h3 f2h1 f2d1 g1h1 f1e1 f1d1 c1e3 c1a3 c1d2 c1b2 b1b6 b1b5 b1b4 b1b3 b1b2 b1a1 f4f5 d3d4 h2h3 g2g3 a2a3 h2h4 g2g4 a2a4",
        mates = { ["f3a8"] = true },
    },
    {
        fen = "2k1b3/2r2p2/ppQ4p/4q2P/1PP5/P6P/8/3R3K",
        moves = "c6e8 c6a8 c6d7 c6c7 c6b7 c6h6 c6g6 c6f6 c6e6 c6d6 c6b6 c6d5 c6c5 c6b5 c6e4 c6a4 c6f3 c6g2 h1g2 h1g1 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1g1 d1f1 d1e1 d1c1 d1b1 d1a1 c4c5 b4b5 h3h4 a3a4",
        mates = { ["c6a8"] = true },
    },
    {
        fen = "7k/3r2pp/5p2/p1p5/1pP5/3P2P1/P3R2P/6K1",
        moves = "e2e8 e2e7 e2e6 e2e5 e2e4 e2e3 e2g2 e2f2 e2d2 e2c2 e2b2 e2e1 g1g2 g1f2 g1h1 g1f1 g3g4 d3d4 h2h3 a2a3 h2h4 a2a4",
        mates = { ["e2e8"] = true },
    },
    {
        fen = "r3qr2/ppp1Nppk/8/7p/3B4/1B6/PPP5/2K4R",
        moves = "e7g8 e7c8 e7g6 e7c6 e7f5 e7d5 d4g7 d4a7 d4f6 d4b6 d4e5 d4c5 d4e3 d4c3 d4f2 d4g1 b3f7 b3e6 b3d5 b3c4 b3a4 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 h1d1 c1d2 c1d1 c1b1 c2c3 a2a3 c2c4 a2a4",
        mates = { ["h1h5"] = true },
    },
    {
        fen = "4r1k1/2p2pp1/p6p/1p5r/5q2/P2Q1P2/1PP2BPP/4R1K1",
        moves = "d3d8 d3h7 d3d7 d3g6 d3d6 d3f5 d3d5 d3b5 d3e4 d3d4 d3c4 d3e3 d3c3 d3b3 d3e2 d3d2 d3f1 d3d1 f2a7 f2b6 f2c5 f2h4 f2d4 f2g3 f2e3 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 e1a1 a3a4 h2h3 g2g3 c2c3 b2b3 h2h4 g2g4 c2c4 b2b4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "5k2/1p1R4/p5K1/6B1/8/b1r5/8/8",
        moves = "d7d8 d7h7 d7g7 d7f7 d7e7 d7c7 d7b7 d7d6 d7d5 d7d4 d7d3 d7d2 d7d1 g6h7 g6h6 g6f6 g6h5 g6f5 g5d8 g5e7 g5h6 g5f6 g5h4 g5f4 g5e3 g5d2 g5c1",
        mates = { ["d7d8"] = true },
    },
    {
        fen = "4kb1r/pp3ppp/4b3/6B1/8/P2B4/1P3P1P/1K2R3",
        moves = "g5d8 g5e7 g5h6 g5f6 g5h4 g5f4 g5e3 g5d2 g5c1 d3h7 d3g6 d3a6 d3f5 d3b5 d3e4 d3c4 d3e2 d3c2 d3f1 e1e6 e1e5 e1e4 e1e3 e1e2 e1h1 e1g1 e1f1 e1d1 e1c1 b1c2 b1c1 b1a1 a3a4 h2h3 f2f3 b2b3 h2h4 f2f4 b2b4",
        mates = { ["d3b5"] = true },
    },
    {
        fen = "4r2k/pp2Np1p/3b2p1/2n3B1/3pP3/7P/PP3PP1/6K1",
        moves = "e7g8 e7c8 e7g6 e7c6 e7f5 e7d5 g5h6 g5f6 g5h4 g5f4 g5e3 g5d2 g5c1 g1h1 g1f1 e4e5 h3h4 g2g3 f2f3 b2b3 a2a3 g2g4 f2f4 b2b4 a2a4",
        mates = { ["g5f6"] = true },
    },
    {
        fen = "2k1r2r/B1p4p/1pp2np1/4b3/2B1p3/2P5/PP3PPP/2KR3R",
        moves = "a7b8 a7b6 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c4f1 h1g1 h1f1 h1e1 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1g1 d1f1 d1e1 c1d2 c1c2 c1b1 h2h3 g2g3 f2f3 b2b3 a2a3 h2h4 g2g4 f2f4 b2b4 a2a4",
        mates = { ["c4a6"] = true },
    },
    {
        fen = "r1b3rk/pp1n2bp/1q1N2p1/2p1P3/4pP2/8/PP2N1PP/R1B2RK1",
        moves = "d6e8 d6c8 d6f7 d6b7 d6f5 d6b5 d6e4 d6c4 e2d4 e2g3 e2c3 g1f2 g1h1 f1f3 f1f2 f1e1 f1d1 c1e3 c1d2 a1b1 e5e6 f4f5 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["d6f7"] = true },
    },
    {
        fen = "1r1q1r1k/pb4pp/5b2/1ppB1p1Q/3n1N2/1P1P2P1/PB3P1P/R4RK1",
        moves = "h5e8 h5h7 h5f7 h5h6 h5g6 h5g5 h5f5 h5h4 h5g4 h5h3 h5f3 h5e2 h5d1 d5g8 d5f7 d5b7 d5e6 d5c6 d5e4 d5c4 d5f3 d5g2 d5h1 f4g6 f4e6 f4h3 f4g2 f4e2 b2d4 b2c3 b2a3 b2c1 g1g2 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 g3g4 b3b4 h2h3 f2f3 a2a3 h2h4 a2a4",
        mates = { ["f4g6"] = true },
    },
    {
        fen = "4r2r/p1p2ppp/2n5/5P2/R3N3/1k6/1P1R1K2/8",
        moves = "e4f6 e4d6 e4g5 e4c5 e4g3 e4c3 a4a7 a4a6 a4a5 a4d4 a4c4 a4b4 a4a3 a4a2 a4a1 f2g3 f2f3 f2e3 f2g2 f2e2 f2g1 f2f1 f2e1 d2d8 d2d7 d2d6 d2d5 d2d4 d2d3 d2e2 d2c2 d2d1 f5f6",
        mates = { ["e4c5"] = true },
    },
    {
        fen = "3r2k1/p3Pppp/8/2p5/2p5/8/5PPP/2q2NK1",
        moves = "g1h1 e7d8 e7e8 h2h3 g2g3 f2f3 h2h4 g2g4 f2f4",
        mates = { ["e7d8"] = true },
    },
    {
        fen = "8/5pp1/1R5p/r2n1k2/5P2/5K2/1P4PP/8",
        moves = "b6b8 b6b7 b6h6 b6g6 b6f6 b6e6 b6d6 b6c6 b6a6 b6b5 b6b4 b6b3 f3g3 f3f2 f3e2 h2h3 g2g3 b2b3 h2h4 g2g4 b2b4",
        mates = { ["g2g4"] = true },
    },
    {
        fen = "8/p5R1/1p2r2k/4B2p/6P1/P7/1KP4P/5r1n",
        moves = "g7g8 g7h7 g7f7 g7e7 g7d7 g7c7 g7b7 g7a7 g7g6 g7g5 e5b8 e5c7 e5f6 e5d6 e5f4 e5d4 e5g3 e5c3 b2c3 b2b3 b2a2 g4h5 g4g5 a3a4 h2h3 c2c3 h2h4 c2c4",
        mates = { ["g4g5"] = true },
    },
    {
        fen = "3r1rk1/2p2pp1/4p2p/p1N2b2/8/1PQ1p3/PBP2qP1/1K5R",
        moves = "c5d7 c5b7 c5e6 c5a6 c5e4 c5a4 c5d3 c3g7 c3f6 c3e5 c3a5 c3d4 c3c4 c3b4 c3e3 c3d3 c3d2 c3e1 b2a3 b2c1 b2a1 h1h6 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 h1d1 h1c1 b1c1 b1a1 b3b4 g2g3 a2a3 g2g4 a2a4",
        mates = { ["c3g7"] = true },
    },
    {
        fen = "8/8/6pk/8/3Q2K1/2P5/8/4qq2",
        moves = "d4h8 d4d8 d4g7 d4d7 d4a7 d4f6 d4d6 d4b6 d4e5 d4d5 d4c5 d4f4 d4e4 d4c4 d4b4 d4a4 d4e3 d4d3 d4f2 d4d2 d4g1 d4d1 c3c4",
        mates = { ["d4h8"] = true },
    },
    {
        fen = "2QN4/p5pp/4pkp1/3n2q1/8/1P5P/P4r2/2R4K",
        moves = "d8f7 d8b7 d8e6 d8c6 c8b8 c8a8 c8d7 c8c7 c8b7 c8e6 c8c6 c8a6 c8c5 c8c4 c8c3 c8c2 c1c7 c1c6 c1c5 c1c4 c1c3 c1c2 c1g1 c1f1 c1e1 c1d1 c1b1 c1a1 h3h4 b3b4 a2a3 a2a4",
        mates = { ["c8e6"] = true },
    },
    {
        fen = "2kr3r/ppp2p1p/q4pb1/3N4/2p1PQP1/3P3P/PPP5/R4K1R",
        moves = "d5e7 d5c7 d5f6 d5b6 d5b4 d5e3 d5c3 f4c7 f4h6 f4f6 f4d6 f4g5 f4f5 f4e5 f4g3 f4f3 f4e3 f4h2 f4f2 f4d2 f4c1 h1h2 h1g1 f1g2 f1f2 f1e2 f1g1 f1e1 a1e1 a1d1 a1c1 a1b1 d3c4 g4g5 e4e5 h3h4 d3d4 c2c3 b2b3 a2a3 b2b4 a2a4",
        mates = { ["f4c7"] = true },
    },
    {
        fen = "1r6/R7/3p1k1p/2pBp1pP/4PpK1/3P1P2/2P5/1r6",
        moves = "a7a8 a7h7 a7g7 a7f7 a7e7 a7d7 a7c7 a7b7 a7a6 a7a5 a7a4 a7a3 a7a2 a7a1 d5g8 d5a8 d5f7 d5b7 d5e6 d5c6 d5c4 d5b3 d5a2 g4h3 d3d4 c2c3 c2c4",
        mates = { ["a7f7"] = true },
    },
    {
        fen = "2r5/8/6p1/3K1k2/p1p4P/2R4P/8/8",
        moves = "d5d6 d5d4 c3c4 c3g3 c3f3 c3e3 c3d3 c3b3 c3a3 c3c2 c3c1 h4h5",
        mates = { ["c3f3"] = true },
    },
    {
        fen = "rn4k1/p4rpp/2pp4/8/3N2bq/1BP5/P1P2PPP/R3R1K1",
        moves = "d4e6 d4c6 d4f5 d4b5 d4f3 d4e2 b3f7 b3e6 b3d5 b3c4 b3a4 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 a1d1 a1c1 a1b1 c3c4 h2h3 g2g3 f2f3 a2a3 f2f4 a2a4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "4rk2/1pp1r1pB/8/p2pR3/1Q1P4/5Pp1/PP3q2/1K6",
        moves = "h7g8 h7g6 h7f5 h7e4 h7d3 h7c2 e5e7 e5e6 e5h5 e5g5 e5f5 e5d5 e5e4 e5e3 e5e2 e5e1 b4e7 b4b7 b4d6 b4b6 b4c5 b4b5 b4a5 b4c4 b4a4 b4c3 b4b3 b4a3 b4d2 b4e1 b1c1 b1a1 f3f4 b2b3 a2a3 a2a4",
        mates = { ["e5f5"] = true },
    },
    {
        fen = "1rn4k/p5pp/5p2/4p3/3n3N/QP1q1PP1/P2B3P/5RK1",
        moves = "h4g6 h4f5 h4g2 a3f8 a3e7 a3a7 a3d6 a3a6 a3c5 a3a5 a3b4 a3a4 a3b2 a3c1 d2h6 d2g5 d2a5 d2f4 d2b4 d2e3 d2c3 d2e1 d2c1 g1g2 g1f2 g1h1 f1f2 f1e1 f1d1 f1c1 f1b1 f1a1 g3g4 f3f4 b3b4 h2h3",
        mates = { ["a3f8"] = true },
    },
    {
        fen = "8/6Q1/8/8/8/8/5K2/6qk",
        moves = "f2f3 f2e2 g7g1",
        mates = { ["g7g1"] = true },
    },
    {
        fen = "rn1q1k1r/pp4p1/4bbBp/8/8/8/PP4PP/RNBQ1RK1",
        moves = "g6e8 g6h7 g6f7 g6h5 g6f5 g6e4 g6d3 g6c2 g1f2 g1h1 f1f6 f1f5 f1f4 f1f3 f1f2 f1e1 d1d8 d1d7 d1d6 d1h5 d1d5 d1g4 d1d4 d1a4 d1f3 d1d3 d1b3 d1e2 d1d2 d1c2 d1e1 c1h6 c1g5 c1f4 c1e3 c1d2 b1c3 b1a3 b1d2 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "k7/pbr2p1p/6p1/8/3QpqP1/R6P/5PK1/8",
        moves = "d4h8 d4d8 d4g7 d4d7 d4a7 d4f6 d4d6 d4b6 d4e5 d4d5 d4c5 d4e4 d4c4 d4b4 d4a4 d4e3 d4d3 d4c3 d4d2 d4b2 d4d1 d4a1 a3a7 a3a6 a3a5 a3a4 a3g3 a3f3 a3e3 a3d3 a3c3 a3b3 a3a2 a3a1 g2h1 g2g1 g2f1 g4g5 h3h4 f2f3",
        mates = { ["d4a7"] = true },
    },
    {
        fen = "7k/p6p/5pp1/3BB3/b7/4P2P/1Pr5/6K1",
        moves = "e5b8 e5c7 e5f6 e5d6 e5f4 e5d4 e5g3 e5c3 e5h2 d5g8 d5a8 d5f7 d5b7 d5e6 d5c6 d5e4 d5c4 d5f3 d5b3 d5g2 d5a2 d5h1 g1h1 g1f1 h3h4 e3e4 b2b3 b2b4",
        mates = { ["e5f6"] = true },
    },
    {
        fen = "2kr1bnr/p2b2pp/1pp5/4B3/2B5/2N5/PPP3PP/R4RK1",
        moves = "e5b8 e5g7 e5c7 e5f6 e5d6 e5f4 e5d4 e5g3 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c3d5 c3b5 c3e4 c3a4 c3e2 c3d1 c3b1 g1f2 g1h1 f1f8 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 h2h3 g2g3 b2b3 a2a3 h2h4 g2g4 b2b4 a2a4",
        mates = { ["c4a6"] = true },
    },
    {
        fen = "3r3r/p1pkN2q/1n2b3/6p1/8/Q2P2P1/PP2PPB1/2R3K1",
        moves = "e7g8 e7c8 e7g6 e7c6 e7f5 e7d5 a3a7 a3d6 a3a6 a3c5 a3a5 a3b4 a3a4 a3c3 a3b3 g2a8 g2b7 g2c6 g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 g1f1 c1c7 c1c6 c1c5 c1c4 c1c3 c1c2 c1f1 c1e1 c1d1 c1b1 c1a1 g3g4 d3d4 f2f3 e2e3 b2b3 f2f4 e2e4 b2b4",
        mates = { ["g2c6"] = true },
    },
    {
        fen = "r1bq1b1r/ppnk2p1/2p1pnBp/8/2PP4/BP3N2/P4PPP/R2Q1RK1",
        moves = "g6e8 g6h7 g6f7 g6h5 g6f5 g6e4 g6d3 g6c2 g6b1 f3g5 f3e5 f3h4 f3d2 f3e1 a3f8 a3e7 a3d6 a3c5 a3b4 a3b2 a3c1 g1h1 f1e1 d1d3 d1e2 d1d2 d1c2 d1e1 d1c1 d1b1 a1c1 a1b1 d4d5 c4c5 b3b4 h2h3 g2g3 h2h4 g2g4",
        mates = { ["f3e5"] = true },
    },
    {
        fen = "8/1b2r1p1/6p1/1p2Pk1p/2p2p1P/1NP2P2/6P1/3KR3",
        moves = "b3c5 b3a5 b3d4 b3d2 b3c1 b3a1 e1e4 e1e3 e1e2 e1h1 e1g1 e1f1 d1e2 d1d2 d1c2 d1c1 e5e6 g2g3 g2g4",
        mates = { ["b3d4"] = true },
    },
    {
        fen = "r4rk1/2q2p1N/pb4pQ/1ppp4/6p1/P1P4P/1P6/2BR3K",
        moves = "h7f8 h7f6 h7g5 h6f8 h6g7 h6g6 h6h5 h6g5 h6h4 h6f4 h6e3 h6d2 h1g2 h1g1 d1d5 d1d4 d1d3 d1d2 d1g1 d1f1 d1e1 c1g5 c1f4 c1e3 c1d2 h3g4 h3h4 c3c4 a3a4 b2b3 b2b4",
        mates = { ["h7f6"] = true },
    },
    {
        fen = "2b3k1/pp3ppp/2pP4/8/2P5/6P1/Pq3PBP/4R1K1",
        moves = "g2c6 g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 e1a1 d6d7 c4c5 g3g4 h2h3 f2f3 a2a3 h2h4 f2f4 a2a4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "8/8/6R1/3r1kpp/3Bpp2/2P4P/3n1PPK/8",
        moves = "g6g8 g6g7 g6h6 g6f6 g6e6 g6d6 g6c6 g6b6 g6a6 g6g5 d4h8 d4g7 d4a7 d4f6 d4b6 d4e5 d4c5 d4e3 h2h1 h2g1 h3h4 c3c4 g2g3 f2f3 g2g4",
        mates = { ["g6f6"] = true },
    },
    {
        fen = "3rr3/pb2kpBp/1p6/6R1/P7/2PR4/5KPP/8",
        moves = "g7h8 g7f8 g7h6 g7f6 g7e5 g7d4 g5g6 g5h5 g5f5 g5e5 g5d5 g5c5 g5b5 g5a5 g5g4 g5g3 d3d8 d3d7 d3d6 d3d5 d3d4 d3h3 d3g3 d3f3 d3e3 d3d2 d3d1 f2g3 f2e3 f2e2 f2g1 f2f1 f2e1 a4a5 c3c4 h2h3 g2g3 h2h4 g2g4",
        mates = { ["g5e5"] = true },
    },
    {
        fen = "6R1/8/8/p7/1p3K2/7k/r5p1/8",
        moves = "g8h8 g8f8 g8e8 g8d8 g8c8 g8b8 g8a8 g8g7 g8g6 g8g5 g8g4 g8g3 g8g2 f4g5 f4f5 f4e5 f4e4 f4f3 f4e3",
        mates = { ["g8h8"] = true },
    },
    {
        fen = "r4rk1/pb1pqpp1/1p2p2p/4P3/3p1P2/P1PQ2P1/7P/1BR1K1R1",
        moves = "d3h7 d3g6 d3a6 d3f5 d3b5 d3e4 d3d4 d3c4 d3f3 d3e3 d3e2 d3d2 d3c2 d3f1 d3d1 g1g2 g1h1 g1f1 e1f2 e1e2 e1d2 e1f1 e1d1 c1c2 c1d1 b1c2 b1a2 c3d4 f4f5 g3g4 c3c4 a3a4 h2h3 h2h4",
        mates = { ["d3h7"] = true },
    },
    {
        fen = "r1b1q2k/pp4pp/2p2r2/4p3/2PpB1nQ/1P1P2P1/PB2PP2/R4RK1",
        moves = "h4h7 h4h6 h4f6 h4h5 h4g5 h4g4 h4h3 h4h2 h4h1 e4h7 e4g6 e4c6 e4f5 e4d5 e4f3 e4g2 e4h1 b2d4 b2c3 b2a3 b2c1 g1g2 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 c4c5 b3b4 f2f3 e2e3 a2a3 f2f4 a2a4",
        mates = { ["h4h7"] = true },
    },
    {
        fen = "r4r1k/pppqn1p1/3p1p2/3B1RB1/3P4/3Q4/PPP3PP/6K1",
        moves = "g5h6 g5f6 g5h4 g5f4 g5e3 g5d2 g5c1 f5f6 f5e5 f5f4 f5f3 f5f2 f5f1 d5g8 d5f7 d5b7 d5e6 d5c6 d5e4 d5c4 d5f3 d5b3 d3a6 d3b5 d3e4 d3c4 d3h3 d3g3 d3f3 d3e3 d3c3 d3b3 d3a3 d3e2 d3d2 d3f1 d3d1 g1f2 g1h1 g1f1 h2h3 g2g3 c2c3 b2b3 a2a3 h2h4 g2g4 c2c4 b2b4 a2a4",
        mates = { ["d3h3"] = true },
    },
    {
        fen = "3rr1k1/pp1q1ppp/1nn5/2p3Q1/2P5/P2P1b2/1B2BPPP/4RK1R",
        moves = "g5d8 g5g7 g5e7 g5h6 g5g6 g5f6 g5h5 g5f5 g5e5 g5d5 g5c5 g5h4 g5g4 g5f4 g5g3 g5e3 g5d2 g5c1 e2f3 e2d1 b2g7 b2f6 b2e5 b2d4 b2c3 b2c1 b2a1 h1g1 f1g1 e1d1 e1c1 e1b1 e1a1 g2f3 d3d4 a3a4 h2h3 g2g3 h2h4 g2g4",
        mates = { ["g5g7"] = true },
    },
    {
        fen = "8/8/8/2p2p1p/1kP2P1P/rP2P3/p1K5/B7",
        moves = "c2d3 c2d2 c2b2 c2d1 c2c1 a1h8 a1g7 a1f6 a1e5 a1d4 a1c3 a1b2 e3e4",
        mates = { ["a1c3"] = true },
    },
    {
        fen = "r4rk1/1b1q1p2/p3pB2/1p4Np/3PBb2/P7/1P3PPP/2R3K1",
        moves = "f6h8 f6d8 f6g7 f6e7 f6e5 g5h7 g5f7 g5e6 g5h3 g5f3 e4h7 e4b7 e4g6 e4c6 e4f5 e4d5 e4f3 e4d3 e4c2 e4b1 g1h1 g1f1 c1c8 c1c7 c1c6 c1c5 c1c4 c1c3 c1c2 c1f1 c1e1 c1d1 c1b1 c1a1 d4d5 a3a4 h2h3 g2g3 f2f3 b2b3 h2h4 g2g4 b2b4",
        mates = { ["e4h7"] = true },
    },
    {
        fen = "r5kr/pb5p/1p4BB/2pPq3/6n1/2N5/PP6/2K2R1R",
        moves = "h6f8 h6g7 h6g5 h6f4 h6e3 h6d2 g6e8 g6h7 g6f7 g6h5 g6f5 g6e4 g6d3 g6c2 g6b1 c3b5 c3e4 c3a4 c3e2 c3d1 c3b1 h1h5 h1h4 h1h3 h1h2 h1g1 f1f8 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1g1 f1e1 f1d1 c1d2 c1c2 c1d1 c1b1 d5d6 b2b3 a2a3 b2b4 a2a4",
        mates = { ["g6f7"] = true },
    },
    {
        fen = "r7/p1qp1rb1/npp1p2k/4P1Np/2PPB1PP/8/PP3P2/R4RK1",
        moves = "g5h7 g5f7 g5e6 g5h3 g5f3 e4h7 e4g6 e4c6 e4f5 e4d5 e4f3 e4d3 e4g2 e4c2 e4h1 e4b1 g1h2 g1g2 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 g4h5 d4d5 c4c5 f2f3 b2b3 a2a3 f2f4 b2b4 a2a4",
        mates = { ["g5f7"] = true },
    },
    {
        fen = "6rk/pbp3pp/1p5N/n7/3PPb2/P2B4/1PKN1rP1/R7",
        moves = "h6g8 h6f7 h6f5 h6g4 d3a6 d3b5 d3c4 d3e2 d3f1 c2c3 c2d1 c2c1 c2b1 a1a2 a1h1 a1g1 a1f1 a1e1 a1d1 a1c1 a1b1 e4e5 d4d5 a3a4 g2g3 b2b3 g2g4 b2b4",
        mates = { ["h6f7"] = true },
    },
    {
        fen = "2k4r/1p2b3/p1q2n1p/PNp1Q1p1/2P5/8/5PPp/3R3K",
        moves = "e5b8 e5e7 e5c7 e5f6 e5e6 e5d6 e5g5 e5f5 e5d5 e5c5 e5f4 e5e4 e5d4 e5g3 e5e3 e5c3 e5h2 e5e2 e5b2 e5e1 e5a1 b5c7 b5a7 b5d6 b5d4 b5c3 b5a3 h1h2 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1g1 d1f1 d1e1 d1c1 d1b1 d1a1 f2f3 f2f4",
        mates = { ["b5a7"] = true },
    },
    {
        fen = "3k4/3P2p1/2PK3p/8/8/8/5PPP/1q6",
        moves = "d6e6 d6e5 d6d5 d6c5 c6c7 h2h3 g2g3 f2f3 h2h4 g2g4 f2f4",
        mates = { ["c6c7"] = true },
    },
    {
        fen = "6k1/p2qP2n/1pp2Pp1/3pB3/3P3P/P1P5/1P3R1K/8",
        moves = "e5b8 e5c7 e5d6 e5f4 e5g3 h2g3 h2g2 h2h1 h2g1 f2f5 f2f4 f2f3 f2g2 f2e2 f2d2 f2c2 f2f1 e7e8 f6f7 h4h5 c3c4 a3a4 b2b3 b2b4",
        mates = { ["f6f7"] = true },
    },
    {
        fen = "8/1p3R2/pp1r1bp1/3r1k2/P3R2P/1P3P2/6PK/8",
        moves = "f7f8 f7h7 f7g7 f7e7 f7d7 f7c7 f7b7 f7f6 e4e8 e4e7 e4e6 e4e5 e4g4 e4f4 e4d4 e4c4 e4b4 e4e3 e4e2 e4e1 h2h3 h2g3 h2h1 h2g1 h4h5 a4a5 f3f4 b3b4 g2g3 g2g4",
        mates = { ["g2g4"] = true },
    },
    {
        fen = "r1b2k1r/bpp2ppp/p6n/P7/1qB5/1N3N2/5PPP/R2Q1RK1",
        moves = "c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4e2 f3g5 f3e5 f3h4 f3d4 f3d2 f3e1 b3c5 b3d4 b3d2 b3c1 g1h1 f1e1 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1e2 d1d2 d1c2 d1e1 d1c1 d1b1 a1a4 a1a3 a1a2 a1c1 a1b1 h2h3 g2g3 h2h4 g2g4",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "r3r1k1/p4ppp/1p6/8/3Qp3/PP2RnPq/1B1P1P1P/3R3K",
        moves = "d4d8 d4g7 d4d7 d4f6 d4d6 d4b6 d4e5 d4d5 d4c5 d4e4 d4c4 d4b4 d4a4 d4d3 d4c3 e3e4 e3f3 e3d3 e3c3 e3e2 e3e1 b2c3 b2c1 b2a1 d1g1 d1f1 d1e1 d1c1 d1b1 d1a1 g3g4 b3b4 a3a4 d2d3",
        mates = { ["d4g7"] = true },
    },
    {
        fen = "r1b4k/p1p2Bpn/1p4P1/2b3qQ/3p4/P2Pr1NP/1PP3P1/R4RK1",
        moves = "f7g8 f7e8 f7e6 f7d5 f7c4 f7b3 f7a2 h5h7 h5h6 h5g5 h5h4 h5g4 h5f3 h5e2 h5d1 g3f5 g3e4 g3e2 g3h1 g1h2 g1f2 g1h1 f1f6 f1f5 f1f4 f1f3 f1f2 f1e1 f1d1 f1c1 f1b1 a1a2 a1e1 a1d1 a1c1 a1b1 g6h7 h3h4 a3a4 c2c3 b2b3 c2c4 b2b4",
        mates = { ["h5h7"] = true },
    },
    {
        fen = "1k1r3r/p7/1PR1bp2/4p3/3pPq2/Q2P1n2/P5B1/5K2",
        moves = "c6c8 c6c7 c6e6 c6d6 c6c5 c6c4 c6c3 c6c2 c6c1 a3f8 a3e7 a3a7 a3d6 a3a6 a3c5 a3a5 a3b4 a3a4 a3c3 a3b3 a3b2 a3c1 g2h3 g2f3 g2h1 f1f2 f1e2 b6a7 b6b7",
        mates = { ["a3a7"] = true },
    },
    {
        fen = "3q2k1/4n1pp/8/2p3N1/1p6/1P5P/r1P2PP1/3R2K1",
        moves = "g5h7 g5f7 g5e6 g5e4 g5f3 g1h2 g1h1 g1f1 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1f1 d1e1 d1c1 d1b1 d1a1 h3h4 g2g3 f2f3 c2c3 g2g4 f2f4 c2c4",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "6rk/8/p4p1p/2r1qN2/4p1P1/7R/P4P1P/5RK1",
        moves = "f5g7 f5e7 f5h6 f5d6 f5h4 f5d4 f5g3 f5e3 h3h6 h3h5 h3h4 h3g3 h3f3 h3e3 h3d3 h3c3 h3b3 h3a3 g1g2 g1h1 f1e1 f1d1 f1c1 f1b1 f1a1 g4g5 f2f3 a2a3 f2f4 a2a4",
        mates = { ["h3h6"] = true },
    },
    {
        fen = "1r3k1r/p1pQ1pq1/4pN2/4b3/7p/7P/P4PP1/1R4K1",
        moves = "d7e8 d7d8 d7c8 d7f7 d7e7 d7c7 d7e6 d7d6 d7c6 d7d5 d7b5 d7d4 d7a4 d7d3 d7d2 d7d1 f6g8 f6e8 f6h7 f6h5 f6d5 f6g4 f6e4 g1h1 g1f1 b1b8 b1b7 b1b6 b1b5 b1b4 b1b3 b1b2 b1f1 b1e1 b1d1 b1c1 b1a1 g2g3 f2f3 a2a3 g2g4 f2f4 a2a4",
        mates = { ["b1b8"] = true },
    },
    {
        fen = "8/8/6p1/R6p/6kP/6P1/p5K1/r7",
        moves = "a5a8 a5a7 a5a6 a5h5 a5g5 a5f5 a5e5 a5d5 a5c5 a5b5 a5a4 a5a3 a5a2 g2h2 g2f2",
        mates = { ["a5g5"] = true },
    },
    {
        fen = "6k1/npq3pp/p3bp2/4p3/QP1pP3/P2P4/3NBPPP/6K1",
        moves = "a4e8 a4d7 a4c6 a4a6 a4b5 a4a5 a4b3 a4c2 a4d1 e2h5 e2g4 e2f3 e2f1 e2d1 d2c4 d2f3 d2b3 d2f1 d2b1 g1h1 g1f1 b4b5 h2h3 g2g3 f2f3 h2h4 g2g4 f2f4",
        mates = { ["a4e8"] = true },
    },
    {
        fen = "r2rb1k1/1p3pp1/p1p1q2p/3p1N2/8/2Q1P3/PPP2PPP/3R1RK1",
        moves = "f5g7 f5e7 f5h6 f5d6 f5h4 f5d4 f5g3 c3g7 c3f6 c3c6 c3e5 c3c5 c3a5 c3d4 c3c4 c3b4 c3d3 c3b3 c3a3 c3d2 c3e1 g1h1 f1e1 d1d5 d1d4 d1d3 d1d2 d1e1 d1c1 d1b1 d1a1 e3e4 h2h3 g2g3 f2f3 b2b3 a2a3 h2h4 g2g4 f2f4 b2b4 a2a4",
        mates = { ["c3g7"] = true },
    },
    {
        fen = "2b2rk1/5pb1/1n2p1P1/1p1pqn1Q/2p4P/1P4R1/2BN1P2/2BK4",
        moves = "h5h8 h5h7 h5h6 h5g5 h5f5 h5g4 h5f3 h5e2 g3g5 g3g4 g3h3 g3f3 g3e3 g3d3 g3c3 g3g2 g3g1 d2e4 d2c4 d2f3 d2f1 d2b1 c2f5 c2e4 c2d3 c2b1 c1a3 c1b2 g6f7 b3c4 b3b4 f2f3 f2f4",
        mates = { ["h5h7"] = true },
    },
    {
        fen = "6k1/pbb3pp/1q6/1p2P2Q/2p2P2/4P3/1P4PP/3rR1K1",
        moves = "h5e8 h5h7 h5f7 h5h6 h5g6 h5g5 h5f5 h5h4 h5g4 h5h3 h5f3 h5e2 h5d1 g1f2 g1h1 g1f1 e1f1 e1d1 e5e6 f4f5 h2h3 g2g3 b2b3 h2h4 g2g4 b2b4",
        mates = { ["h5e8"] = true },
    },
    {
        fen = "3R1r1k/6pp/p6B/1q6/8/8/6PP/R6K",
        moves = "d8f8 d8e8 d8c8 d8b8 d8a8 d8d7 d8d6 d8d5 d8d4 d8d3 d8d2 d8d1 h6g7 h6g5 h6f4 h6e3 h6d2 h6c1 h1g1 a1a6 a1a5 a1a4 a1a3 a1a2 a1g1 a1f1 a1e1 a1d1 a1c1 a1b1 h2h3 g2g3 h2h4 g2g4",
        mates = { ["d8f8"] = true },
    },
    {
        fen = "4r3/4P3/7R/2B5/2p2P1p/1p6/1P3KBk/2q5",
        moves = "h6h8 h6h7 h6g6 h6f6 h6e6 h6d6 h6c6 h6b6 h6a6 h6h5 h6h4 c5a7 c5d6 c5b6 c5d4 c5b4 c5e3 c5a3 g2a8 g2b7 g2c6 g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 f2f3 f2e2 f4f5",
        mates = { ["h6h4"] = true },
    },
    {
        fen = "2r3r1/1bqNbpk1/p5p1/1ppp4/8/Q1P1PN2/PP3PPR/K6R",
        moves = "d7f8 d7b8 d7f6 d7b6 d7e5 d7c5 f3g5 f3e5 f3h4 f3d4 f3d2 f3g1 f3e1 a3a6 a3c5 a3a5 a3b4 a3a4 a3b3 h2h8 h2h7 h2h6 h2h5 h2h4 h2h3 h1g1 h1f1 h1e1 h1d1 h1c1 h1b1 a1b1 e3e4 c3c4 g2g3 b2b3 g2g4 b2b4",
        mates = { ["h2h7"] = true },
    },
    {
        fen = "8/pp3Bpk/2b5/8/3P4/6R1/P2r2P1/6K1",
        moves = "f7g8 f7e8 f7g6 f7e6 f7h5 f7d5 f7c4 f7b3 g3g7 g3g6 g3g5 g3g4 g3h3 g3f3 g3e3 g3d3 g3c3 g3b3 g3a3 g1h2 g1h1 g1f1 d4d5 a2a3 a2a4",
        mates = { ["g3h3"] = true },
    },
    {
        fen = "2bk3r/5pp1/1q1p1n1p/1B6/8/4B3/PPP3P1/4R1K1",
        moves = "b5e8 b5d7 b5c6 b5a6 b5c4 b5a4 b5d3 b5e2 b5f1 e3b6 e3c5 e3d4 e3f2 g1h2 g1f2 g1h1 g1f1 e1e2 e1f1 e1d1 e1c1 e1b1 e1a1 g2g3 c2c3 b2b3 a2a3 g2g4 c2c4 b2b4 a2a4",
        mates = { ["e3b6"] = true },
    },
    {
        fen = "r2q2kr/1p5p/p1np1bBB/4N3/P3P3/2N5/1PP3PP/R2b1RK1",
        moves = "h6f8 h6g7 h6g5 h6f4 h6e3 h6d2 h6c1 g6e8 g6h7 g6f7 g6h5 g6f5 e5f7 e5d7 e5c6 e5g4 e5c4 e5f3 e5d3 c3d5 c3b5 c3e2 c3a2 c3d1 c3b1 g1f2 g1h1 f1f6 f1f5 f1f4 f1f3 f1f2 f1e1 f1d1 a1a3 a1a2 a1d1 a1c1 a1b1 a4a5 h2h3 g2g3 b2b3 h2h4 g2g4 b2b4",
        mates = { ["g6f7"] = true },
    },
    {
        fen = "r2k1br1/1p1bn1pp/1p1Np3/n2pP3/6q1/P2BBN2/1P3PPP/R4RK1",
        moves = "d6e8 d6c8 d6f7 d6b7 d6f5 d6b5 d6e4 d6c4 f3g5 f3h4 f3d4 f3d2 f3e1 e3h6 e3b6 e3g5 e3c5 e3f4 e3d4 e3d2 e3c1 d3h7 d3g6 d3a6 d3f5 d3b5 d3e4 d3c4 d3e2 d3c2 d3b1 g1h1 f1e1 f1d1 f1c1 f1b1 a1a2 a1e1 a1d1 a1c1 a1b1 a3a4 h2h3 g2g3 b2b3 h2h4 b2b4",
        mates = { ["e3b6"] = true },
    },
    {
        fen = "r5rk/ppqb2pp/7N/2p5/4P3/8/PP3PPP/R1B2RK1",
        moves = "h6g8 h6f7 h6f5 h6g4 g1h1 f1e1 f1d1 c1g5 c1f4 c1e3 c1d2 a1b1 e4e5 h2h3 g2g3 f2f3 b2b3 a2a3 h2h4 g2g4 f2f4 b2b4 a2a4",
        mates = { ["h6f7"] = true },
    },
    {
        fen = "r2qkb1r/3npp2/p7/1ppn4/2N2P1p/3P4/PP2Q1PP/RNB2RK1",
        moves = "c4d6 c4b6 c4e5 c4a5 c4e3 c4a3 c4d2 e2e7 e2e6 e2h5 e2e5 e2g4 e2e4 e2f3 e2e3 e2f2 e2d2 e2c2 e2e1 e2d1 g1f2 g1h1 f1f3 f1f2 f1e1 f1d1 c1e3 c1d2 b1c3 b1a3 b1d2 f4f5 d3d4 h2h3 g2g3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["c4d6"] = true },
    },
    {
        fen = "rn1qrk2/pp3pbB/2p5/3p4/3P1Nn1/2N5/PPP3PP/2KR1R2",
        moves = "h7g8 h7g6 h7f5 h7e4 h7d3 f4g6 f4e6 f4h5 f4d5 f4h3 f4d3 f4e2 c3d5 c3b5 c3e4 c3a4 c3e2 c3b1 f1f3 f1f2 f1h1 f1g1 f1e1 d1d3 d1d2 d1e1 c1d2 c1b1 h2h3 g2g3 b2b3 a2a3 h2h4 b2b4 a2a4",
        mates = { ["f4g6"] = true },
    },
    {
        fen = "rn4k1/ppq2ppp/2p5/8/5Pn1/2NP4/PPP3BP/R3Q1K1",
        moves = "c3d5 c3b5 c3e4 c3a4 c3e2 c3d1 c3b1 g2c6 g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1h4 e1e4 e1g3 e1e3 e1f2 e1e2 e1d2 e1f1 e1d1 e1c1 e1b1 a1d1 a1c1 a1b1 f4f5 d3d4 h2h3 b2b3 a2a3 h2h4 b2b4 a2a4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "r2q1rk1/pbp2ppp/5b2/2p2Q2/8/3B4/PP1N1PPP/R4RK1",
        moves = "f5c8 f5h7 f5d7 f5g6 f5f6 f5e6 f5h5 f5g5 f5e5 f5d5 f5c5 f5g4 f5f4 f5e4 f5h3 f5f3 d3a6 d3b5 d3e4 d3c4 d3e2 d3c2 d3b1 d2e4 d2c4 d2f3 d2b3 d2b1 g1h1 f1e1 f1d1 f1c1 f1b1 a1e1 a1d1 a1c1 a1b1 h2h3 g2g3 f2f3 b2b3 a2a3 h2h4 g2g4 f2f4 b2b4 a2a4",
        mates = { ["f5h7"] = true },
    },
    {
        fen = "rn1q1r1k/b1p3pp/p7/1p2PpNQ/3P4/1b5P/P4PP1/R1B2RK1",
        moves = "h5e8 h5h7 h5f7 h5h6 h5g6 h5h4 h5g4 h5f3 h5e2 h5d1 g5h7 g5f7 g5e6 g5e4 g5f3 g1h2 g1h1 f1e1 f1d1 c1f4 c1e3 c1a3 c1d2 c1b2 a1b1 a2b3 e5e6 d4d5 h3h4 g2g3 f2f3 a2a3 g2g4 f2f4 a2a4",
        mates = { ["h5h7"] = true },
    },
    {
        fen = "rn2kbnr/ppp1pppp/8/8/6Q1/7P/PPPP1K1P/RNB2B1q",
        moves = "g4c8 g4g7 g4d7 g4g6 g4e6 g4h5 g4g5 g4f5 g4h4 g4f4 g4e4 g4d4 g4c4 g4b4 g4a4 g4g3 g4f3 g4g2 g4e2 g4g1 g4d1 f2g3 f2e3 f2e2 f2e1 f1a6 f1b5 f1c4 f1d3 f1g2 f1e2 b1c3 b1a3 h3h4 d2d3 c2c3 b2b3 a2a3 d2d4 c2c4 b2b4 a2a4",
        mates = { ["g4c8"] = true },
    },
    {
        fen = "3r2k1/1p3ppp/p7/8/4p1n1/2P1B1P1/PP3PP1/2KR4",
        moves = "e3a7 e3h6 e3b6 e3g5 e3c5 e3f4 e3d4 e3d2 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1h1 d1g1 d1f1 d1e1 c1c2 c1b1 c3c4 f2f3 b2b3 a2a3 f2f4 b2b4 a2a4",
        mates = { ["d1d8"] = true },
    },
    {
        fen = "8/8/r7/7R/p1kPKPrP/Bp6/8/8",
        moves = "h5h8 h5h7 h5h6 h5g5 h5f5 h5e5 h5d5 h5c5 h5b5 h5a5 e4f5 e4e5 e4f3 e4e3 a3f8 a3e7 a3d6 a3c5 a3b4 a3b2 a3c1 d4d5",
        mates = { ["h5c5"] = true },
    },
    {
        fen = "2k1b1R1/1p3p1p/3Q4/p2pP3/3q4/r6P/5P2/4K3",
        moves = "g8h8 g8f8 g8e8 g8g7 g8g6 g8g5 g8g4 g8g3 g8g2 g8g1 d6f8 d6d8 d6b8 d6e7 d6d7 d6c7 d6h6 d6g6 d6f6 d6e6 d6c6 d6b6 d6a6 d6d5 d6c5 d6b4 d6a3 e1e2 e1f1 e5e6 h3h4 f2f3 f2f4",
        mates = { ["g8e8"] = true },
    },
    {
        fen = "8/1R6/1p1r1kp1/p7/5PPP/1B1p4/PP3r2/3K4",
        moves = "b7b8 b7h7 b7g7 b7f7 b7e7 b7d7 b7c7 b7a7 b7b6 b3g8 b3f7 b3e6 b3d5 b3c4 b3a4 b3c2 d1e1 d1c1 h4h5 g4g5 f4f5 a2a3 a2a4",
        mates = { ["b7f7"] = true },
    },
    {
        fen = "5k2/5P2/4PK2/p2B4/P7/8/8/2q5",
        moves = "f6g6 f6f5 f6e5 d5a8 d5b7 d5c6 d5e4 d5c4 d5f3 d5b3 d5g2 d5a2 d5h1 e6e7",
        mates = { ["e6e7"] = true },
    },
    {
        fen = "5k2/pp1P3p/4P1pP/2p3r1/2P5/1P3p2/P4K2/8",
        moves = "f2f3 f2e3 f2f1 f2e1 d7d8 e6e7 b3b4 a2a3 a2a4",
        mates = { ["d7d8"] = true },
    },
    {
        fen = "8/1R3pp1/p3pk2/P6P/1P3KP1/1r6/3p4/8",
        moves = "b7b8 b7f7 b7e7 b7d7 b7c7 b7a7 b7b6 b7b5 f4e4 h5h6 g4g5 b4b5",
        mates = { ["g4g5"] = true },
    },
    {
        fen = "rnb2rk1/pp2qpp1/4p2p/3p4/2BQ4/5N1P/PB3KP1/R7",
        moves = "d4g7 d4a7 d4f6 d4b6 d4e5 d4d5 d4c5 d4h4 d4g4 d4f4 d4e4 d4e3 d4d3 d4c3 d4d2 d4d1 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c4f1 f3g5 f3e5 f3h4 f3h2 f3d2 f3g1 f3e1 f2g3 f2e3 f2e2 f2g1 f2f1 f2e1 b2c3 b2a3 b2c1 a1h1 a1g1 a1f1 a1e1 a1d1 a1c1 a1b1 h3h4 g2g3 a2a3 g2g4 a2a4",
        mates = { ["d4g7"] = true },
    },
    {
        fen = "4Qq1k/1pr5/p3p3/3p2N1/5p2/2p5/P1P2PP1/4K3",
        moves = "e8f8 e8d8 e8c8 e8b8 e8a8 e8f7 e8e7 e8d7 e8g6 e8e6 e8c6 e8h5 e8b5 e8a4 g5h7 g5f7 g5e6 g5e4 g5h3 g5f3 e1e2 e1f1 e1d1 g2g3 f2f3 a2a3 g2g4 a2a4",
        mates = { ["e8f8"] = true },
    },
    {
        fen = "r1bqr2R/3n1pk1/2p1p3/pp1p4/3P1QP1/2N5/PPP1P3/2KR1B2",
        moves = "h8g8 h8f8 h8e8 h8h7 h8h6 h8h5 h8h4 h8h3 h8h2 h8h1 f4b8 f4f7 f4c7 f4h6 f4f6 f4d6 f4g5 f4f5 f4e5 f4e4 f4g3 f4f3 f4e3 f4h2 f4f2 f4d2 c3d5 c3b5 c3e4 c3a4 c3b1 f1h3 f1g2 d1d3 d1d2 d1e1 c1d2 c1b1 g4g5 e2e3 b2b3 a2a3 e2e4 b2b4 a2a4",
        mates = { ["f4h6"] = true },
    },
    {
        fen = "r2r3k/1p2pB2/2p1P1Qp/6pP/qP3b2/3p1P2/p1P5/K2R3R",
        moves = "f7g8 f7e8 g6g8 g6h7 g6g7 g6h6 g6f6 g6g5 g6f5 g6e4 g6d3 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 d1d3 d1d2 d1g1 d1f1 d1e1 d1c1 d1b1 a1b2 c2d3 b4b5 c2c3 c2c4",
        mates = { ["g6h6"] = true },
    },
    {
        fen = "r1bq2r1/pp1nk1b1/2p1pnB1/2Pp3p/3P1B2/1N2P2P/2Q2PP1/1R3RK1",
        moves = "g6e8 g6h7 g6f7 g6h5 g6f5 g6e4 g6d3 f4b8 f4c7 f4h6 f4d6 f4g5 f4e5 f4g3 f4h2 b3a5 b3d2 b3c1 b3a1 c2f5 c2e4 c2c4 c2d3 c2c3 c2e2 c2d2 c2b2 c2a2 c2d1 c2c1 g1h2 g1h1 f1e1 f1d1 f1c1 b1b2 b1e1 b1d1 b1c1 b1a1 h3h4 e3e4 g2g3 f2f3 g2g4",
        mates = { ["f4d6"] = true },
    },
    {
        fen = "r4bkr/pppqp1pp/6B1/7Q/2PP4/2N1P2P/PP4P1/R5K1",
        moves = "g6e8 g6h7 g6f7 g6f5 g6e4 g6d3 g6c2 g6b1 h5h7 h5h6 h5g5 h5f5 h5e5 h5d5 h5c5 h5b5 h5a5 h5h4 h5g4 h5f3 h5e2 h5d1 c3d5 c3b5 c3e4 c3a4 c3e2 c3d1 c3b1 g1h2 g1f2 g1h1 g1f1 a1f1 a1e1 a1d1 a1c1 a1b1 d4d5 c4c5 h3h4 e3e4 g2g3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["g6f7"] = true },
    },
    {
        fen = "rnb2b1r/ppk3pp/2p5/4p3/2B1Pp1B/2N5/PPP3PP/2KR3R",
        moves = "h4d8 h4e7 h4f6 h4g5 h4g3 h4f2 h4e1 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c4f1 c3d5 c3b5 c3a4 c3e2 c3b1 h1g1 h1f1 h1e1 d1d8 d1d7 d1d6 d1d5 d1d4 d1d3 d1d2 d1g1 d1f1 d1e1 c1d2 c1b1 h2h3 g2g3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["h4d8"] = true },
    },
    {
        fen = "r5rk/1pR3pp/p7/3pNb2/3P4/PP5P/KB4P1/7n",
        moves = "c7c8 c7g7 c7f7 c7e7 c7d7 c7b7 c7c6 c7c5 c7c4 c7c3 c7c2 c7c1 e5f7 e5d7 e5g6 e5c6 e5g4 e5c4 e5f3 e5d3 b2c3 b2c1 b2a1 a2a1 h3h4 b3b4 a3a4 g2g3 g2g4",
        mates = { ["e5f7"] = true },
    },
    {
        fen = "r2k3r/1p2bppp/p2p4/1BN1n3/8/4PP2/PP2K2P/2RR4",
        moves = "c5d7 c5b7 c5e6 c5a6 c5e4 c5a4 c5d3 c5b3 b5e8 b5d7 b5c6 b5a6 b5c4 b5a4 b5d3 e2f2 e2d2 e2f1 e2e1 d1d6 d1d5 d1d4 d1d3 d1d2 d1h1 d1g1 d1f1 d1e1 c1c4 c1c3 c1c2 c1b1 c1a1 f3f4 e3e4 h2h3 b2b3 a2a3 h2h4 b2b4 a2a4",
        mates = { ["c5b7"] = true },
    },
    {
        fen = "5r1k/6pb/3P4/4N2R/Pp6/1B5P/5bPK/4q3",
        moves = "h5h7 h5h6 h5g5 h5f5 h5h4 e5f7 e5d7 e5g6 e5c6 e5g4 e5c4 e5f3 e5d3 b3g8 b3f7 b3e6 b3d5 b3c4 b3c2 b3a2 b3d1 d6d7 a4a5 h3h4 g2g3 g2g4",
        mates = { ["e5g6"] = true },
    },
    {
        fen = "r1b4k/pp4pp/5b2/2p1R3/P1B5/2PP1rPq/1P3P1P/R1B3K1",
        moves = "e5e8 e5e7 e5e6 e5h5 e5g5 e5f5 e5d5 e5c5 e5e4 e5e3 e5e2 e5e1 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4b3 c4a2 g1h1 c1h6 c1g5 c1f4 c1e3 c1d2 a1a3 a1a2 a1b1 a4a5 g3g4 d3d4 b2b3 b2b4",
        mates = { ["e5e8"] = true },
    },
    {
        fen = "5q1k/p6r/8/8/3p2Rr/1P1P4/P5K1/5R2",
        moves = "g4g8 g4g7 g4g6 g4g5 g4h4 g4f4 g4e4 g4d4 g4g3 g2g3 g2g1 f1f8 f1f7 f1f6 f1f5 f1f4 f1f3 f1f2 f1h1 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 b3b4 a2a3 a2a4",
        mates = { ["f1f8"] = true },
    },
    {
        fen = "8/R4p2/3pk1p1/PK1Np2p/4P3/6PP/3b4/2r5",
        moves = "a7a8 a7f7 a7e7 a7d7 a7c7 a7b7 a7a6 d5e7 d5c7 d5f6 d5b6 d5f4 d5b4 d5e3 d5c3 b5b6 b5a6 b5a4 a5a6 h3h4 g3g4",
        mates = { ["a7e7"] = true },
    },
    {
        fen = "3R1r1k/pp4pp/2p4r/5p2/1P1qp3/P3P2P/5PPK/3R4",
        moves = "d8f8 d8e8 d8c8 d8b8 d8a8 d8d7 d8d6 d8d5 d8d4 h2g3 h2h1 h2g1 d1d4 d1d3 d1d2 d1h1 d1g1 d1f1 d1e1 d1c1 d1b1 d1a1 e3d4 b4b5 h3h4 a3a4 g2g3 f2f3 g2g4 f2f4",
        mates = { ["d8f8"] = true },
    },
    {
        fen = "r2q1rk1/pp4pp/2pbp1p1/8/1PPQP1n1/P7/1B3PPP/RN3RK1",
        moves = "d4g7 d4a7 d4f6 d4d6 d4b6 d4e5 d4d5 d4c5 d4e3 d4d3 d4c3 d4d2 d4d1 b2c3 b2c1 g1h1 f1e1 f1d1 f1c1 b1c3 b1d2 a1a2 e4e5 c4c5 b4b5 a3a4 h2h3 g2g3 f2f3 h2h4 f2f4",
        mates = { ["d4g7"] = true },
    },
    {
        fen = "r2q2r1/ppp2p1k/7p/4nN2/4P2P/1PPP4/2PQ2P1/R5K1",
        moves = "f5g7 f5e7 f5h6 f5d6 f5d4 f5g3 f5e3 d2h6 d2g5 d2f4 d2e3 d2f2 d2e2 d2e1 d2d1 d2c1 g1h2 g1f2 g1h1 g1f1 a1a7 a1a6 a1a5 a1a4 a1a3 a1a2 a1f1 a1e1 a1d1 a1c1 a1b1 h4h5 d3d4 c3c4 b3b4 g2g3 g2g4",
        mates = { ["d2h6"] = true },
    },
    {
        fen = "r4k2/ppQ2p1p/3p2pq/4p3/2B1P3/3P1bb1/PPP5/1K4R1",
        moves = "c7d8 c7c8 c7b8 c7f7 c7e7 c7d7 c7b7 c7d6 c7c6 c7b6 c7c5 c7a5 c4f7 c4e6 c4a6 c4d5 c4b5 c4b3 g1g3 g1g2 g1h1 g1f1 g1e1 g1d1 g1c1 b1a1 d3d4 c2c3 b2b3 a2a3 b2b4 a2a4",
        mates = { ["c7f7"] = true },
    },
    {
        fen = "r4rk1/pp3ppp/2pp4/4P3/6q1/2P5/PPQb4/1K1R3R",
        moves = "c2h7 c2g6 c2f5 c2e4 c2a4 c2d3 c2b3 c2d2 c2c1 h1h7 h1h6 h1h5 h1h4 h1h3 h1h2 h1g1 h1f1 h1e1 d1d2 d1g1 d1f1 d1e1 d1c1 b1a1 e5d6 e5e6 c3c4 b2b3 a2a3 b2b4 a2a4",
        mates = { ["c2h7"] = true },
    },
    {
        fen = "3k4/2pn2p1/q2b2Q1/6p1/3p4/2P2P1P/1P3P2/4R1K1",
        moves = "g6e8 g6h7 g6g7 g6f7 g6h6 g6f6 g6e6 g6d6 g6h5 g6g5 g6f5 g6e4 g6d3 g6c2 g6b1 g1g2 g1h1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 e1a1 c3d4 h3h4 f3f4 c3c4 b2b3 b2b4",
        mates = { ["g6e8"] = true, ["e1e8"] = true },
    },
    {
        fen = "rnbq1knr/ppp3bp/3p1p2/7Q/2B1P3/8/PPPP2PP/RNB2RK1",
        moves = "h5e8 h5h7 h5f7 h5h6 h5g6 h5g5 h5f5 h5e5 h5d5 h5c5 h5b5 h5a5 h5h4 h5g4 h5h3 h5f3 h5e2 h5d1 c4g8 c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 g1f2 g1h1 f1f6 f1f5 f1f4 f1f3 f1f2 f1e1 f1d1 b1c3 b1a3 e4e5 h2h3 g2g3 d2d3 c2c3 b2b3 a2a3 h2h4 g2g4 d2d4 b2b4 a2a4",
        mates = { ["h5f7"] = true },
    },
    {
        fen = "r4rk1/1p3pp1/8/2ppPbqQ/3b4/7R/P4PPP/5RK1",
        moves = "h5h8 h5h7 h5f7 h5h6 h5g6 h5g5 h5h4 h5g4 h5f3 h5e2 h5d1 h3h4 h3g3 h3f3 h3e3 h3d3 h3c3 h3b3 h3a3 g1h1 f1e1 f1d1 f1c1 f1b1 f1a1 e5e6 g2g3 a2a3 g2g4 a2a4",
        mates = { ["h5h8"] = true },
    },
    {
        fen = "8/8/7p/8/2Q3P1/4q3/3p2K1/4k3",
        moves = "c4g8 c4c8 c4f7 c4c7 c4e6 c4c6 c4a6 c4d5 c4c5 c4b5 c4f4 c4e4 c4d4 c4b4 c4a4 c4d3 c4c3 c4b3 c4e2 c4c2 c4a2 c4f1 c4c1 g2h2 g2h1 g4g5",
        mates = { ["c4f1"] = true },
    },
    {
        fen = "2R5/1p1b1kp1/5p1p/2B2P2/6PK/7P/8/1r6",
        moves = "c8h8 c8g8 c8f8 c8e8 c8d8 c8b8 c8a8 c8c7 c8c6 c5f8 c5e7 c5a7 c5d6 c5b6 c5d4 c5b4 c5e3 c5a3 c5f2 c5g1 h4h5 h4g3 g4g5",
        mates = { ["c8f8"] = true },
    },
    {
        fen = "rn2k2r/p2ppp1p/5np1/1B6/4b3/5N2/P2B1PPP/2R2RK1",
        moves = "b5d7 b5c6 b5a6 b5c4 b5a4 b5d3 b5e2 f3g5 f3e5 f3h4 f3d4 f3e1 d2h6 d2g5 d2a5 d2f4 d2b4 d2e3 d2c3 d2e1 g1h1 f1e1 f1d1 c1c8 c1c7 c1c6 c1c5 c1c4 c1c3 c1c2 c1e1 c1d1 c1b1 c1a1 h2h3 g2g3 a2a3 h2h4 g2g4 a2a4",
        mates = { ["c1c8"] = true },
    },
    {
        fen = "1rb3k1/pp1p1rpp/8/8/2B5/8/Pq3PPP/R3R1K1",
        moves = "c4f7 c4e6 c4a6 c4d5 c4b5 c4d3 c4b3 c4e2 c4f1 g1h1 g1f1 e1e8 e1e7 e1e6 e1e5 e1e4 e1e3 e1e2 e1f1 e1d1 e1c1 e1b1 a1d1 a1c1 a1b1 h2h3 g2g3 f2f3 a2a3 h2h4 g2g4 f2f4 a2a4",
        mates = { ["e1e8"] = true },
    },
    {
        fen = "6r1/3r1k2/2p3p1/1p6/P7/2B1R3/2n3PP/R5K1",
        moves = "e3e8 e3e7 e3e6 e3e5 e3e4 e3h3 e3g3 e3f3 e3d3 e3e2 e3e1 c3h8 c3g7 c3f6 c3e5 c3a5 c3d4 c3b4 c3d2 c3b2 c3e1 g1f2 g1h1 g1f1 a1a3 a1a2 a1f1 a1e1 a1d1 a1c1 a1b1 a4b5 a4a5 h2h3 g2g3 h2h4 g2g4",
        mates = { ["a1f1"] = true },
    },
    {
        fen = "7k/p6p/1bpp1r2/3r4/PP2q3/6R1/1B3PP1/5RK1",
        moves = "g3g8 g3g7 g3g6 g3g5 g3g4 g3h3 g3f3 g3e3 g3d3 g3c3 g3b3 g3a3 b2f6 b2e5 b2d4 b2c3 b2a3 b2c1 b2a1 g1h2 g1h1 f1e1 f1d1 f1c1 f1b1 f1a1 b4b5 a4a5",
        mates = { ["b2f6"] = true },
    },
    {
        fen = "k4r1r/p7/3P4/3q4/8/P3B3/5NB1/1R4K1",
        moves = "e3a7 e3h6 e3b6 e3g5 e3c5 e3f4 e3d4 e3d2 e3c1 g2d5 g2e4 g2h3 g2f3 g2h1 g2f1 f2g4 f2e4 f2h3 f2d3 f2h1 f2d1 g1f1 b1b8 b1b7 b1b6 b1b5 b1b4 b1b3 b1b2 b1f1 b1e1 b1d1 b1c1 b1a1 d6d7 a3a4",
        mates = { ["g2d5"] = true },
    },
    {
        fen = "3r3r/R1R1bp2/3k4/3npP1p/8/4BP2/1P5P/6K1",
        moves = "c7c8 c7e7 c7d7 c7b7 c7c6 c7c5 c7c4 c7c3 c7c2 c7c1 a7a8 a7b7 a7a6 a7a5 a7a4 a7a3 a7a2 a7a1 e3h6 e3b6 e3g5 e3c5 e3f4 e3d4 e3f2 e3d2 e3c1 g1g2 g1f2 g1h1 g1f1 f5f6 f3f4 h2h3 b2b3 h2h4 b2b4",
        mates = { ["e3c5"] = true },
    },
    {
        fen = "2r3rk/6bp/1q4pN/1P2p3/P4p2/4P3/5PPP/1B2RK2",
        moves = "h6g8 h6f7 h6f5 h6g4 f1e2 f1g1 e1e2 e1d1 e1c1 b1g6 b1f5 b1e4 b1d3 b1c2 b1a2 e3f4 a4a5 e3e4 h2h3 g2g3 f2f3 h2h4 g2g4",
        mates = { ["h6f7"] = true },
    },
    {
        fen = "3rr3/1p3p1p/p4n2/3p1k1P/4pP1R/2P5/PP2NKP1/7R",
        moves = "h4g4 h4h3 h4h2 f2g3 f2e3 f2g1 f2f1 f2e1 e2d4 e2g3 e2g1 e2c1 h1h3 h1h2 h1g1 h1f1 h1e1 h1d1 h1c1 h1b1 h1a1 h5h6 c3c4 g2g3 b2b3 a2a3 g2g4 b2b4 a2a4",
        mates = { ["e2d4"] = true },
    },
    {
        fen = "r1b1r3/pp4pk/2p1n3/3pN1qN/3P1p2/5K2/PP3P2/6RR",
        moves = "h5g7 h5f6 h5f4 h5g3 e5f7 e5d7 e5g6 e5c6 e5g4 e5c4 e5d3 f3e2 h1h4 h1h3 h1h2 g1g5 g1g4 g1g3 g1g2 g1f1 g1e1 g1d1 g1c1 g1b1 g1a1 b2b3 a2a3 b2b4 a2a4",
        mates = { ["h5f6"] = true },
    },
    {
        fen = "8/pkP3b1/1p5p/5pp1/2R5/6P1/r4P1P/6K1",
        moves = "c4c6 c4c5 c4h4 c4g4 c4f4 c4e4 c4d4 c4b4 c4a4 c4c3 c4c2 c4c1 g1g2 g1h1 g1f1 c7c8 g3g4 h2h3 f2f3 h2h4 f2f4",
        mates = { ["c7c8"] = true },
    },
    {
        fen = "3r3k/ppP3pp/8/8/8/8/Pr3PPP/5NK1",
        moves = "g1h1 f1g3 f1e3 f1d2 c7d8 c7c8 h2h3 g2g3 f2f3 a2a3 h2h4 g2g4 f2f4 a2a4",
        mates = { ["c7d8"] = true },
    },
    {
        fen = "5rk1/r5Pp/2b1p2Q/p2pP3/P7/8/1Pq3PP/R6K",
        moves = "h6h7 h6g6 h6f6 h6e6 h6h5 h6g5 h6h4 h6f4 h6h3 h6e3 h6d2 h6c1 h1g1 a1a3 a1a2 a1g1 a1f1 a1e1 a1d1 a1c1 a1b1 g7f8 h2h3 g2g3 b2b3 h2h4 g2g4 b2b4",
        mates = { ["g7f8"] = true },
    },
    {
        fen = "rk1r4/pp2Q1bp/2p1B1p1/4q2n/8/4B2P/P1P2PP1/6K1",
        moves = "e7f8 e7e8 e7d8 e7g7 e7f7 e7d7 e7c7 e7b7 e7f6 e7d6 e7g5 e7c5 e7h4 e7b4 e7a3 e6g8 e6c8 e6f7 e6d7 e6f5 e6d5 e6g4 e6c4 e6b3 e3a7 e3h6 e3b6 e3g5 e3c5 e3f4 e3d4 e3d2 e3c1 g1h1 g1f1 h3h4 g2g3 f2f3 c2c3 a2a3 g2g4 f2f4 c2c4 a2a4",
        mates = { ["e7d8"] = true },
    },
    {
        fen = "2rq1rk1/p2nbppp/1p2p3/1P1b4/P2Q4/4PN2/1B2BPPP/R4RK1",
        moves = "d4g7 d4f6 d4b6 d4e5 d4d5 d4c5 d4h4 d4g4 d4f4 d4e4 d4c4 d4b4 d4d3 d4c3 d4d2 d4d1 f3g5 f3e5 f3h4 f3d2 f3e1 e2c4 e2d3 e2d1 b2c3 b2a3 b2c1 g1h1 f1e1 f1d1 f1c1 f1b1 a1a3 a1a2 a1e1 a1d1 a1c1 a1b1 a4a5 e3e4 h2h3 g2g3 h2h4 g2g4",
        mates = { ["d4g7"] = true },
    },
}
