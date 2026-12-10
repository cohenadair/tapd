// The website's playable demo: a simplified version of the app's game. It plays
// itself until the visitor taps a target.

// The app's standard palette and gradient: mobile/lib/target_palette.dart and
// target_color.dart.
const colors = ["#FF0000", "#FFA500", "#FFFF00", "#00FF00", "#0000FF", "#800080", "#FF00FF", "#00FFFF"];
const names = {
  colors: ["red", "orange", "yellow", "green", "blue", "purple", "pink", "cyan"],
  shape: ["square", "star", "triangle", "ring", "diamond", "plus", "cross", "crescent"],
  fruit: ["apple", "orange", "lemon", "pear", "blueberry", "grapes", "watermelon", "coconut"],
  animal: ["pig", "cat", "duck", "frog", "penguin", "mouse", "dog", "cow"],
  jewel: ["ruby", "citrine", "topaz", "emerald", "sapphire", "amethyst", "aquamarine", "diamond"],
};

const columns = 4;
const targetsPerChange = 10; // Matches the app's Normal difficulty.
const demoSpeed = 80; // Pixels per second.
const playerSpeed = 110;
const matchChance = 0.2;

const $ = (id) => document.getElementById(id);
const demo = document.querySelector(".demo");
const board = $("board");
const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");

let type = "colors";
let current = 3;
let score = 0;
let playing = false; // True once the visitor taps a target.
let paused = reducedMotion.matches;
let overSince = null;
let rows = [];
let width = 0;
let lastTime = 0;

const random = (count) => Math.floor(Math.random() * count);

const shade = (hex, factor) =>
  `rgb(${[1, 3, 5].map((i) => Math.round(parseInt(hex.slice(i, i + 2), 16) * factor)).join(" ")})`;

function paint(element, index) {
  element.dataset.index = index;
  element.classList.toggle("round", type === "colors");
  const color = colors[index];
  element.style.backgroundImage = type === "colors"
    ? `radial-gradient(closest-side, ${color}, ${shade(color, 0.985)} 25%, ${shade(color, 0.94)} 50%, ${shade(color, 0.864)} 75%, ${shade(color, 0.757)})`
    // Exported from the app's own painters: mobile/lib/target_shape.dart,
    // target_sticker.dart and target_jewel.dart.
    : `url(/targets/${type}${index}.webp)`;
}

function target(index) {
  const element = document.createElement("span");
  element.className = "t";
  paint(element, index);
  return element;
}

function showCurrent() {
  paint($("current"), current);
  $("current").setAttribute("aria-label", names[type][current]);
}

function setScore(value) {
  score = value;
  $("score").textContent = value;
}

function addRow(y) {
  const element = document.createElement("div");
  element.className = "row";
  for (let i = 0; i < columns; i++) {
    element.append(target(Math.random() < matchChance ? current : random(colors.length)));
  }
  element.style.transform = `translateY(${y}px)`;
  board.append(element);
  rows.push({ element, y });
}

function build() {
  board.replaceChildren();
  rows = [];
  width = board.clientWidth;
  const size = width / columns;
  const top = parseFloat(getComputedStyle(demo).getPropertyValue("--hud-height"));
  for (let y = top; y > -size * 2; y -= size) addRow(y);
  for (let y = top + size; y < board.clientHeight; y += size) addRow(y);
}

function hit(element) {
  element.classList.add("hit");
  setScore(score + 1);
  if (score % targetsPerChange === 0) {
    current = (current + 1 + random(colors.length - 1)) % colors.length;
    showCurrent();
  }
}

function setPaused(value) {
  paused = value;
  demo.classList.toggle("paused", paused);
  $("pause").setAttribute("aria-label", paused ? "Play demo" : "Pause demo");
  if (overSince === null) {
    $("hint").textContent = paused
      ? (playing ? "Paused" : "Press play to start")
      : (playing ? "" : "Tap to try it");
  }
}

function restart() {
  overSince = null;
  playing = true;
  setScore(0);
  build();
  setPaused(false);
}

board.addEventListener("pointerdown", (event) => {
  if (overSince !== null) {
    // A short wait, so a second quick tap doesn't skip past the mistake.
    if (performance.now() - overSince > 600) restart();
    return;
  }

  const element = event.target.closest(".row .t");
  if (paused || !element || element.classList.contains("hit")) return;

  const matches = Number(element.dataset.index) === current;
  if (!playing) {
    playing = true;
    setScore(0);
    $("hint").textContent = "";
    // A first tap that misses only starts the run, since "Tap to try it"
    // invites a tap anywhere.
    if (!matches) return;
  }

  if (matches) {
    hit(element);
  } else {
    element.classList.add("wrong");
    overSince = performance.now();
    $("hint").textContent = "Game over. Tap to play again";
  }
});

$("pause").addEventListener("click", () => {
  if (overSince !== null) restart();
  else setPaused(!paused);
});

function logoRow() {
  document.querySelector(".logo-row").replaceChildren(...[0, 1, 2, 3, 4].map(target));
}

document.querySelector(".types").addEventListener("change", (event) => {
  type = event.target.value;
  board.querySelectorAll(".t").forEach((element) => paint(element, Number(element.dataset.index)));
  showCurrent();
  logoRow();
});

// Each switcher option shows one of its own targets.
document.querySelectorAll(".types input").forEach((input, i) => {
  type = input.value;
  paint(input.nextElementSibling, [3, 0, 0, 3, 0][i]);
});
type = document.querySelector(".types input:checked").value;

function frame(time) {
  const seconds = Math.min(0.05, (time - lastTime) / 1000 || 0);
  lastTime = time;

  if (!paused && overSince === null) {
    const height = board.clientHeight;
    const size = width / columns;
    let highest = Infinity;
    rows.forEach((row) => {
      row.y += seconds * (playing ? playerSpeed : demoSpeed);
      row.element.style.transform = `translateY(${row.y}px)`;
      highest = Math.min(highest, row.y);
      if (!playing && row.y > height * 0.55) {
        [...row.element.children]
          .filter((e) => Number(e.dataset.index) === current && !e.classList.contains("hit"))
          .forEach(hit);
      }
    });
    if (highest > -size) addRow(highest - size);
    rows = rows.filter((row) => row.y < height || (row.element.remove(), false));
  }
  requestAnimationFrame(frame);
}

// Rebuilt only when the width changes; mobile browsers change the height as
// their toolbars show and hide.
new ResizeObserver(() => {
  if (board.clientWidth !== width) build();
}).observe(board);

logoRow();
showCurrent();
build();
setPaused(paused);
requestAnimationFrame(frame);
