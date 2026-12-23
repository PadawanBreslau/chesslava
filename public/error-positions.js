import "./gchessboard.js";

const positions = [
  ["White to move · Fork", "Tactical middlegame", "r2q1rk1/pp2bppp/2n1bn2/3pp3/4P3/1NN1BP2/PPPQ2PP/2KR1B1R w - - 0 10"],
  ["White to move · Back Rank", "Back-rank tactics", "3r2k1/5ppp/p7/1p6/8/1P4P1/P4P1P/3RR1K1 w - - 0 24"],
  ["Black to move · Skewer", "Major-piece tactics", "r4rk1/pp3ppp/2p1p3/3p4/3P4/2P1PN2/PP3PPP/R2Q1RK1 b - - 0 15"],
  ["White to move · Smothered Mate", "Classic Philidor Pattern", "r5rk/pp3p1p/3p1N2/2p5/4P3/1P6/P1P2PPP/R3R1K1 w - - 0 22"],
  ["White to move · Lucena Endgame", "Rook Endgame Study", "3K4/3P4/8/8/8/8/4r3/3R2k1 w - - 0 54"],
];

const panel = document.querySelector(".position");
const board = panel.querySelector("g-chess-board");
const meta = panel.querySelector(".position-meta");
const caption = panel.querySelector("figcaption");
let index = Math.floor(Math.random() * positions.length);

function render() {
  const [label, title, fen] = positions[index];
  board.setAttribute("fen", fen);
  board.setAttribute("interactive", "");
  meta.textContent = label;
  caption.textContent = title;
}

panel.querySelectorAll("[data-position]").forEach((button) => button.addEventListener("click", () => {
  const action = button.dataset.position;
  index = action === "first" ? 0 : action === "last" ? positions.length - 1
    : (index + (action === "previous" ? -1 : 1) + positions.length) % positions.length;
  render();
}));

panel.querySelector(".shuffle").addEventListener("click", () => {
  index = (index + 1 + Math.floor(Math.random() * (positions.length - 1))) % positions.length;
  render();
});

render();
panel.hidden = false;
