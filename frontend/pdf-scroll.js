// Scrollen im PDF: das Mausrad scrollt weich statt in Sprüngen. Am Anfang und Ende federt die Seite wie unter macOS: wer mit
// Schwung an den Rand kommt, schießt ein Stück darüber hinaus, wer am Rand weiterzieht, spürt wachsenden Widerstand; losgelassen
// läuft die Seite auf einer kritisch gedämpften Feder zurück, ohne nachzuschwingen. Chrome macht das von sich aus nur für die
// ganze Seite. Strg + Mausrad zoomt (pdf-viewer.js), seitliches Scrollen und die Tastatur bleiben beim Browser.



// --- Konstanten ---

// Zeitkonstante, mit der die Seite dem Mausrad folgt: nach so vielen ms sind rund zwei Drittel des Wegs geschafft
const SCROLL_FOLLOW_MS = 90;
// Kleinere Reste springen direkt ans Ziel, sonst schleicht die Bewegung ewig aus
const SNAP_PX = 0.5;
// Weicht die Position stärker ab als erwartet, hat jemand anderes gescrollt (Seitenwechsel, Sprung zu einem Beleg)
const FOREIGN_SCROLL_PX = 2;
// So weit darf das Ziel des Mausrads über den Rand hinaus liegen; daraus entsteht der Schwung beim Ankommen
const MAX_TARGET_OVERSHOOT_PX = 600;

// Feder am Rand (Eigenfrequenz in 1/s): bei 13 ist sie nach gut einer halben Sekunde in Ruhe
const SPRING_FREQUENCY = 13;
// Schwung, den ein Pixel Mausrad über den Rand hinaus der Feder gibt (in px/s)
const WHEEL_IMPULSE = 9;
// Sichtbar geht es nie weiter über den Rand; der Widerstand wächst, je näher es diesem Wert kommt
const MAX_OVERSCROLL_PX = 140;
const MAX_EDGE_VELOCITY = 4000;
const SPRING_REST_PX = 0.3;
const SPRING_REST_VELOCITY = 8;

// Die Feder wird in kleinen Schritten gerechnet, damit sie auch bei ruckelnden Bildern stabil bleibt
const PHYSICS_STEP_MS = 4;
// Längere Pausen zwischen zwei Bildern (Tab im Hintergrund) zählen nicht als Bewegung
const MAX_FRAME_MS = 64;
const LINE_HEIGHT_PX = 16;



// --- Zustand ---

const scrollContainer = document.getElementById("pdf-container");
const scrollContent = document.getElementById("pdf-pages");
const reducedMotionQuery = window.matchMedia("(prefers-reduced-motion: reduce)");

// Lage im Inhalt in Kommazahlen (der Browser rundet scrollTop auf ganze Pixel) und das Ziel, dem sie folgt
let position = 0;
let target = 0;

// Strecke über den Rand hinaus und ihre Geschwindigkeit; positiv heißt über das Ende, negativ über den Anfang
let overscroll = 0;
let overscrollVelocity = 0;

let isAnimating = false;
let lastFrameTime = 0;



// --- Lage ---

function maxScrollTop() {
  return scrollContainer.scrollHeight - scrollContainer.clientHeight;
}



function clampToContent(value) {
  return Math.min(Math.max(value, 0), maxScrollTop());
}



function limitTarget(value) {
  const lowest = -MAX_TARGET_OVERSHOOT_PX;
  const highest = maxScrollTop() + MAX_TARGET_OVERSHOOT_PX;

  return Math.min(Math.max(value, lowest), highest);
}



function isSpringActive() {
  return overscroll !== 0 || overscrollVelocity !== 0;
}



// Steht die Seite still am Rand, in den das Mausrad gerade weiter will?
function isRestingAtEdge(direction) {
  if (Math.abs(target - position) >= SNAP_PX) {
    return false;
  }

  if (direction < 0) {
    return position <= 0;
  }

  return position >= maxScrollTop();
}



function applyPosition() {
  scrollContainer.scrollTop = position;
  scrollContent.style.transform = overscroll === 0 ? "" : `translateY(${-overscroll}px)`;
}



function wasScrolledElsewhere() {
  return Math.abs(scrollContainer.scrollTop - position) > FOREIGN_SCROLL_PX;
}



function syncWithBrowser() {
  position = scrollContainer.scrollTop;
  target = position;
  overscroll = 0;
  overscrollVelocity = 0;
}



// --- Mausrad ---

function scrollByWheel(deltaY) {
  if (!isAnimating) {
    syncWithBrowser();
  }

  if (isSpringActive() || isRestingAtEdge(Math.sign(deltaY))) {
    pushSpring(deltaY);
  } else {
    target = limitTarget(target + deltaY);
  }

  startAnimation();
}



// Nach außen wird es immer zäher, nach innen hilft das Mausrad der Feder zurück
function pushSpring(deltaY) {
  const isOutward = overscroll === 0 || Math.sign(deltaY) === Math.sign(overscroll);
  const stretch = Math.min(Math.abs(overscroll) / MAX_OVERSCROLL_PX, 1);
  const resistance = isOutward ? (1 - stretch) ** 2 : 1;

  overscrollVelocity += deltaY * WHEEL_IMPULSE * resistance;
}



// --- Bewegung ---

function startAnimation() {
  if (isAnimating) {
    return;
  }

  isAnimating = true;
  lastFrameTime = performance.now();
  requestAnimationFrame(stepAnimation);
}



function stepAnimation(now) {
  if (wasScrolledElsewhere()) {
    stopAnimation();
    return;
  }

  // Der Zeitstempel des ersten Bildes kann vor dem Start liegen
  const elapsed = Math.min(Math.max(now - lastFrameTime, 1), MAX_FRAME_MS);
  lastFrameTime = now;

  if (isSpringActive()) {
    stepSpring(elapsed);
  } else {
    stepScroll(elapsed);
  }

  settleIfDone();
  applyPosition();

  if (isAnimating) {
    requestAnimationFrame(stepAnimation);
  }
}



function stopAnimation() {
  isAnimating = false;
  overscroll = 0;
  overscrollVelocity = 0;
  scrollContent.style.transform = "";
}



function settleIfDone() {
  if (isSpringActive() || Math.abs(target - position) >= SNAP_PX) {
    return;
  }

  position = clampToContent(target);
  isAnimating = false;
}



// Die Seite folgt dem Ziel; läuft sie dabei über den Rand, übernimmt die Feder ihren Schwung
function stepScroll(elapsed) {
  const previous = position;
  position += (target - position) * (1 - Math.exp(-elapsed / SCROLL_FOLLOW_MS));

  const bound = clampToContent(position);
  if (bound === position) {
    return;
  }

  const velocity = (position - previous) / (elapsed / 1000);
  overscroll = position - bound;
  overscrollVelocity = Math.min(Math.max(velocity, -MAX_EDGE_VELOCITY), MAX_EDGE_VELOCITY);
  position = bound;
  target = bound;
}



// Kritisch gedämpfte Feder: schnellstmöglich zurück zum Rand, ohne über ihn hinaus in den Inhalt zu schwingen
function stepSpring(elapsed) {
  for (let done = 0; done < elapsed; done += PHYSICS_STEP_MS) {
    const step = Math.min(PHYSICS_STEP_MS, elapsed - done) / 1000;
    const acceleration = -2 * SPRING_FREQUENCY * overscrollVelocity - SPRING_FREQUENCY ** 2 * overscroll;
    const previous = overscroll;

    overscrollVelocity += acceleration * step;
    overscroll += overscrollVelocity * step;
    overscroll = Math.min(Math.max(overscroll, -MAX_OVERSCROLL_PX), MAX_OVERSCROLL_PX);

    // Zieht das Mausrad die Seite zurück in den Inhalt, ist die Feder fertig
    if (previous !== 0 && Math.sign(overscroll) !== Math.sign(previous)) {
      overscroll = 0;
      overscrollVelocity = 0;
      return;
    }
  }

  if (Math.abs(overscroll) < SPRING_REST_PX && Math.abs(overscrollVelocity) < SPRING_REST_VELOCITY) {
    overscroll = 0;
    overscrollVelocity = 0;
  }
}



// --- Einstiegspunkt ---

function wheelDeltaInPixels(event) {
  if (event.deltaMode === WheelEvent.DOM_DELTA_LINE) {
    return event.deltaY * LINE_HEIGHT_PX;
  }

  return event.deltaY;
}



function isVerticalWheel(event) {
  if (event.ctrlKey || event.shiftKey) {
    return false;
  }

  return Math.abs(event.deltaY) >= Math.abs(event.deltaX);
}



scrollContainer.addEventListener("wheel", (event) => {
  if (!isVerticalWheel(event) || reducedMotionQuery.matches) {
    return;
  }

  event.preventDefault();
  scrollByWheel(wheelDeltaInPixels(event));
}, { passive: false });
