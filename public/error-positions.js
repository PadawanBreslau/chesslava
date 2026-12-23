(() => {
  const positions = [
    ["White to move · Fork", "Tactical middlegame", "r2q1rk1/pp2bppp/2n1bn2/3pp3/4P3/1NN1BP2/PPPQ2PP/2KR1B1R"],
    ["White to move · Back Rank", "Back-rank tactics", "3r2k1/5ppp/p7/1p6/8/1P4P1/P4P1P/3RR1K1"],
    ["Black to move · Skewer", "Major-piece tactics", "r4rk1/pp3ppp/2p1p3/3p4/3P4/2P1PN2/PP3PPP/R2Q1RK1"],
    ["White to move · Smothered Mate", "Classic Philidor Pattern", "r5rk/pp3p1p/3p1N2/2p5/4P3/1P6/P1P2PPP/R3R1K1"],
    ["White to move · Lucena Endgame", "Rook Endgame Study", "3K4/3P4/8/8/8/8/4r3/3R2k1"],
  ];
  const glyphs = { k: "♚", q: "♛", r: "♜", b: "♝", n: "♞", p: "♟" };
  const panel = document.querySelector(".position");
  const board = panel.querySelector(".board");
  const meta = panel.querySelector(".position-meta");
  const caption = panel.querySelector("figcaption");
  let index = Math.floor(Math.random() * positions.length);

  function square(piece, dark) {
    const cell = document.createElement("span");
    cell.className = "square";
    if (dark) cell.classList.add("dark");
    if (piece !== "." && piece === piece.toUpperCase()) cell.classList.add("white");
    cell.textContent = glyphs[piece.toLowerCase()] ? `${glyphs[piece.toLowerCase()]}\uFE0E` : "";
    return cell;
  }

  function render() {
    const [label, title, placement] = positions[index];
    const rows = placement.split("/").map((row) => row.replace(/[1-8]/g, (count) => ".".repeat(Number(count))));
    board.replaceChildren(...rows.flatMap((row, rank) =>
      Array.from(row, (piece, file) => square(piece, (file + rank) % 2 !== 0))
    ));
    meta.textContent = label;
    caption.textContent = title;
  }

  panel.querySelector(".shuffle").addEventListener("click", () => {
    index = (index + 1 + Math.floor(Math.random() * (positions.length - 1))) % positions.length;
    render();
  });
  render();
  panel.hidden = false;
})();
