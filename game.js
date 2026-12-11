const WIDTH = 1152;
const HEIGHT = 640;
const BRIDGE = 337;
const BANK_LEFT = 525;
const BANK_RIGHT = 635;
const canvas = document.querySelector('#field');
const shell = document.querySelector('.shell');
const byId = id => document.getElementById(id);
const assets = ['keep', 'enemy', 'keep-damaged', 'enemy-damaged', 'tower', ...Array.from({length: 4}, (_, i) => 'grass-' + i),
  ...Array.from({length: 3}, (_, i) => 'raider-' + i)];
const treeSpecies = ['birch', 'pine'];
const resourceArt = [
  ...treeSpecies.flatMap(species => [species, species + '-fallen', species + '-stump']),
  'gold-rich', 'gold-low', 'gold-empty'
];
const workerAnimations = {
  idle: {frames: 4, fps: 4},
  walk: {frames: 6, fps: 10},
  chop: {frames: 6, fps: 10},
  carry: {frames: 6, fps: 10},
  'carry-gold': {frames: 6, fps: 10}
};
const guardAnimations = {
  idle: {frames: 4, fps: 4},
  walk: {frames: 6, fps: 10},
  attack: {frames: 6, fps: 10}
};
const animatedUnits = {
  worker: {path: 'lenhador', animations: workerAnimations},
  guard: {path: 'guerreiro', animations: guardAnimations}
};
const chopDuration = workerAnimations.chop.frames / workerAnimations.chop.fps;
const guardAttackDuration = guardAnimations.attack.frames / guardAnimations.attack.fps;

const cards = {
  worker: {wood: 0, gold: 40},
  guard: {wood: 35, gold: 30},
  tower: {wood: 75, gold: 0}
};
const names = {keep: 'Posto do Alvorecer', worker: 'Peão', guard: 'Guarda', tower: 'Torre de vigia',
  enemy: 'Forte rival', raider: 'Saqueador', tree: 'Bosque', gold: 'Veio de ouro'};
const stats = {
  keep: [350, 36], enemy: [310, 38], worker: [48, 12], guard: [90, 13], raider: [63, 13],
  tower: [170, 25], tree: [1, 20], gold: [1, 19]
};
const distance = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
const clamp = (number, min, max) => Math.max(min, Math.min(max, number));
const isUnit = entity => ['worker', 'guard', 'raider'].includes(entity.kind);
const isResource = entity => entity.kind === 'tree' || entity.kind === 'gold';
function texture(entity, elapsed = 0) {
  if (entity.kind === 'tree') {
    const species = treeSpecies[entity.frame];
    if (entity.stock > 0) return species;
    return species + (elapsed < entity.fallUntil ? '-fallen' : '-stump');
  }
  if (entity.kind === 'gold') {
    if (entity.stock === 0) return 'gold-empty';
    return entity.stock <= 80 ? 'gold-low' : 'gold-rich';
  }
  if (animatedUnits[entity.kind]) return entity.kind + '-idle';
  if (isUnit(entity)) return entity.kind + '-' + entity.frame;
  if (['keep', 'enemy'].includes(entity.kind) && entity.health <= entity.maxHealth / 2) {
    return entity.kind + '-damaged';
  }
  return entity.kind;
}

function pointerOn(element, event) {
  const bounds = element.getBoundingClientRect();
  if (shell.classList.contains('rotate-play-mode')) {
    return {x: event.clientY - bounds.top, y: bounds.right - event.clientX,
      width: bounds.height, height: bounds.width};
  }
  return {x: event.clientX - bounds.left, y: event.clientY - bounds.top,
    width: bounds.width, height: bounds.height};
}

function describeButton(button, label, symbol) {
  button.textContent = symbol;
  button.setAttribute('aria-label', label);
  button.title = label;
}

function bindFullscreen() {
  const button = byId('fullscreen');
  const portrait = window.matchMedia('(orientation: portrait)');
  let active = false;
  let locked = false;

  function render() {
    shell.classList.toggle('play-mode', active);
    shell.classList.toggle('rotate-play-mode', active && portrait.matches);
    document.body.classList.toggle('playing-fullscreen', active);
    button.setAttribute('aria-pressed', String(active));
    describeButton(button, active ? 'Sair da tela cheia' : 'Tela cheia', active ? '▣' : '□');
  }

  function reset() {
    active = false;
    if (locked) screen.orientation.unlock();
    locked = false;
    render();
  }

  button.addEventListener('click', async () => {
    if (active) {
      if (document.fullscreenElement === document.documentElement) await document.exitFullscreen();
      reset();
      return;
    }
    active = true;
    render();
    try {
      await document.documentElement.requestFullscreen?.();
    } catch {
      // Embedded browsers can deny native fullscreen. Keep the viewport layout.
    }
    if (!active || document.fullscreenElement !== document.documentElement || !screen.orientation?.lock) return;
    try {
      await screen.orientation.lock('landscape');
      if (active) locked = true;
      else screen.orientation.unlock();
    } catch {
      // The CSS rotation keeps touch coordinates aligned in portrait.
    }
  });

  portrait.addEventListener('change', render);
  document.addEventListener('fullscreenchange', () => {
    if (!document.fullscreenElement && active) reset();
  });
  document.addEventListener('keydown', event => {
    if (event.code === 'Escape' && active && !document.fullscreenElement && !event.defaultPrevented) reset();
  });
}

class Valley extends Phaser.Scene {
  preload() {
    for (const asset of assets) this.load.image(asset, 'assets/' + asset + '.png');
    for (const asset of resourceArt) this.load.image(asset, 'assets/recursos/' + asset + '.png');
    for (const [kind, {path, animations}] of Object.entries(animatedUnits)) {
      for (const state of Object.keys(animations)) {
        this.load.spritesheet(kind + '-' + state, 'assets/' + path + '/' + state + '.png', {
          frameWidth: 64, frameHeight: 64
        });
      }
    }
  }

  create() {
    this.makeTerrain();
    this.effects = this.add.graphics().setDepth(900);
    this.selection = this.add.graphics().setDepth(1);
    this.reset();
    this.bindControls();
    bindFullscreen();
  }

  makeTerrain() {
    const surface = this.textures.createCanvas('valley', WIDTH, HEIGHT);
    const context = surface.context;
    const rng = new Phaser.Math.RandomDataGenerator(['alvorecer']);
    for (let y = 0; y < HEIGHT; y += 64) {
      for (let x = 0; x < WIDTH; x += 64) {
        context.drawImage(this.textures.get('grass-' + rng.between(0, 3)).getSourceImage(), x, y);
      }
    }
    const land = (points, fill) => {
      context.fillStyle = fill;
      context.beginPath();
      points.forEach(([x, y], i) => i ? context.lineTo(x, y) : context.moveTo(x, y));
      context.fill();
    };
    const path = (points, color, lineWidth) => {
      context.strokeStyle = color;
      context.lineWidth = lineWidth;
      context.lineCap = 'round';
      context.lineJoin = 'round';
      context.beginPath();
      points.forEach(([x, y], i) => i ? context.lineTo(x, y) : context.moveTo(x, y));
      context.stroke();
    };
    const road = [[34,438],[134,407],[234,367],[338,352],[452,338],[690,337],[780,349],[919,377],[1118,405]];
    path(road, '#a6a465', 67);
    path(road, '#c2ac75', 54);
    path(road, '#cbb682', 40);
    for (let i = 0; i < 140; i++) {
      const x = rng.between(7, WIDTH - 8);
      const y = rng.between(18, HEIGHT - 9);
      land([[x,y],[x+4,y-3],[x+8,y],[x+7,y+3],[x+2,y+3]], rng.pick(['#7b995b','#9bb772','#b0bc77']));
    }
    const shore = [[541,0],[536,85],[556,146],[554,213],[534,273],[542,332],[548,398],[528,465],[516,539],[532,640]];
    const river = (offset, size, color) => land([
      ...shore.map(([x,y]) => [x+offset,y]),
      ...shore.slice().reverse().map(([x,y]) => [x+offset+size,y])
    ], color);
    river(-12, 108, '#6c8b61');
    river(-7, 98, '#8ac0a4');
    river(0, 86, '#579da0');
    river(12, 60, '#4d919b');
    for (let i = 0; i < 77; i++) {
      const y = rng.between(1, HEIGHT - 5);
      const index = shore.findIndex(([, bound]) => bound > y);
      const [a, b] = shore.slice(index - 1, index + 1);
      const edge = a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]);
      const x = Math.round(edge) + rng.between(5, 57);
      context.fillStyle = rng.pick(['#78b4b2','#8ac7bb','#619fa7']);
      context.fillRect(x, y, rng.between(4, 20), 2);
    }
    context.fillStyle = '#604f43';
    context.fillRect(523, 310, 122, 56);
    context.fillStyle = '#9c724f';
    context.fillRect(525, 313, 118, 48);
    for (let x = 526; x < 642; x += 8) {
      context.fillStyle = rng.pick(['#c29a66','#d1aa73','#b78b5c']);
      context.fillRect(x, 317, 7, 37);
    }
    for (const y of [309, 356]) {
      context.fillStyle = '#b08b5c';
      context.fillRect(521, y, 125, 5);
      for (const x of [522, 551, 582, 612, 642]) {
        context.fillStyle = '#644b40';
        context.fillRect(x, y - 5, 5, 13);
        context.fillStyle = '#d2ab70';
        context.fillRect(x, y - 5, 5, 3);
      }
    }
    surface.refresh();
    this.add.image(0, 0, 'valley').setOrigin(0);
  }

  reset() {
    for (const entity of this.entities ?? []) entity.image.destroy();
    this.entities = [];
    this.selected = [];
    this.resources = {wood: 100, gold: 65};
    this.elapsed = 0;
    const startX = canvas.clientWidth / canvas.clientHeight < 1.4 ? 0 : .5;
    this.mapPosition = {x: startX, y: .5};
    canvas.style.objectPosition = `${startX * 100}% 50%`;
    this.nextRaid = 38;
    this.nextHud = 0;
    this.paused = false;
    this.ended = false;
    this.placing = false;
    this.drag = null;
    this.marker = null;
    this.keep = this.spawn('keep', 192, 281, 'blue');
    this.fort = this.spawn('enemy', 956, 278, 'red');
    for (const [kind, x, y] of [['worker',150,322],['worker',189,337],['worker',227,325],['guard',293,319]]) {
      this.spawn(kind, x, y, 'blue');
    }
    for (const [x,y] of [[828,334],[902,323],[994,328]]) this.spawn('raider',x,y,'red');
    const trees = [[42,140],[105,105],[169,136],[240,105],[293,157],[350,111],[461,147],[500,97],
      [34,284],[69,460],[128,491],[202,541],[270,526],[335,573],[420,534],[478,591],[455,434],
      [691,138],[747,103],[807,145],[875,116],[962,112],[1031,134],[1113,111],[1134,273]];
    trees.push([685,504],[744,567],[813,512],[910,562],[984,525],[1051,572],[1127,514],[1082,436]);
    trees.forEach(([x,y], index) => this.spawn('tree',x,y,'neutral',index % treeSpecies.length));
    for (const [x,y] of [[360,252],[411,263],[315,221],[738,247],[782,235],[1020,463]]) {
      this.spawn('gold', x, y, 'neutral');
    }
    this.selected = [this.keep];
    this.notice = 'Selecione um peão e dê uma ordem sobre uma árvore ou um veio de ouro.';
    this.announceMatchState('');
    this.updateCameraButtons();
    this.updateHud();
  }

  spawn(kind, x, y, side, frame = 0) {
    const [health, radius] = stats[kind];
    const entity = {kind, x, y, side, frame, health, maxHealth: health, radius, order: null,
      cooldown: 0, walk: 0, flash: 0, stock: kind === 'tree' ? 120 : kind === 'gold' ? 160 : undefined};
    const anchor = isUnit(entity) ? (animatedUnits[kind] ? 51/64 : 163/192)
      : isResource(entity) ? 114/128 : kind === 'tower' ? 113/128 : 173/192;
    if (animatedUnits[kind]) {
      entity.animation = 'idle';
      entity.animationTime = 0;
    }
    entity.image = this.add.image(x, y, texture(entity)).setOrigin(.5, anchor).setDepth(y);
    this.entities.push(entity);
    return entity;
  }

  mapView(width, height) {
    const scale = Math.max(width / WIDTH, height / HEIGHT);
    return {scale, width: width / scale, height: height / scale,
      x: (WIDTH - width / scale) * this.mapPosition.x,
      y: (HEIGHT - height / scale) * this.mapPosition.y};
  }

  centerMap(x, y) {
    const view = this.mapView(canvas.clientWidth, canvas.clientHeight);
    this.mapPosition.x = view.width >= WIDTH ? .5 : clamp((x - view.width / 2) / (WIDTH - view.width), 0, 1);
    this.mapPosition.y = view.height >= HEIGHT ? .5 : clamp((y - view.height / 2) / (HEIGHT - view.height), 0, 1);
    canvas.style.objectPosition = `${this.mapPosition.x * 100}% ${this.mapPosition.y * 100}%`;
  }

  updateCameraButtons() {
    const view = this.mapView(canvas.clientWidth, canvas.clientHeight);
    const horizontal = WIDTH - view.width > 2;
    const vertical = HEIGHT - view.height > 2;
    byId('pan-left').hidden = byId('pan-right').hidden = !horizontal;
    byId('pan-up').hidden = byId('pan-down').hidden = !vertical;
  }

  bindControls() {
    const point = event => {
      const position = pointerOn(canvas, event);
      const view = this.mapView(position.width, position.height);
      return {
        x: clamp(view.x + position.x / view.scale, 0, WIDTH),
        y: clamp(view.y + position.y / view.scale, 0, HEIGHT)
      };
    };
    const pan = (x, y) => {
      const view = this.mapView(canvas.clientWidth, canvas.clientHeight);
      this.centerMap(view.x + view.width * (.5 + x / 3), view.y + view.height * (.5 + y / 3));
    };
    const panDirections = [
      ['pan-left', 'ArrowLeft', -1, 0], ['pan-right', 'ArrowRight', 1, 0],
      ['pan-up', 'ArrowUp', 0, -1], ['pan-down', 'ArrowDown', 0, 1]
    ];
    for (const [id, , x, y] of panDirections) byId(id).onclick = () => pan(x, y);
    document.addEventListener('keydown', event => {
      const direction = panDirections.find(([, key]) => event.key === key);
      if (!direction) return;
      event.preventDefault();
      pan(direction[2], direction[3]);
    });
    new ResizeObserver(() => this.updateCameraButtons()).observe(canvas);
    canvas.addEventListener('contextmenu', event => event.preventDefault());
    canvas.addEventListener('pointerdown', event => {
      if (this.paused || this.ended) return;
      const where = point(event);
      canvas.focus({preventScroll: true});
      if (event.button === 2) {
        if (this.placing) this.cancelTower();
        else this.command(where);
        return;
      }
      if (event.button !== 0) return;
      if (this.placing) {
        this.placeTower(where);
        return;
      }
      this.drag = {start: where, end: where};
      canvas.setPointerCapture(event.pointerId);
    });
    canvas.addEventListener('pointermove', event => {
      this.cursor = point(event);
      if (this.drag) this.drag.end = this.cursor;
    });
    canvas.addEventListener('pointercancel', () => { this.drag = null; });
    canvas.addEventListener('pointerup', event => {
      if (!this.drag || this.paused || this.ended) return;
      const {start} = this.drag;
      const end = point(event);
      this.drag = null;
      if (distance(start, end) < 10) {
        const entity = this.hit(end, item => item.side === 'blue');
        if (entity) this.selected = event.shiftKey ? [...new Set([...this.selected, entity])] : [entity];
        else if (event.pointerType === 'touch') this.command(end);
        else if (!event.shiftKey) this.selected = [];
      } else {
        const box = this.bounds(start, end);
        this.selected = this.entities.filter(item => item.side === 'blue' && isUnit(item)
          && item.x >= box.x && item.x <= box.x + box.width && item.y >= box.y && item.y <= box.y + box.height);
      }
      this.updateHud();
    });
    document.addEventListener('keydown', event => {
      if (event.repeat || (event.code === 'Space' && event.target instanceof HTMLButtonElement)) return;
      if (event.code === 'Space') {
        event.preventDefault();
        this.togglePause();
      }
      if (event.code === 'Escape' && this.placing) {
        event.preventDefault();
        this.cancelTower();
      }
      if (this.paused || this.ended) return;
      if (event.code === 'KeyA') {
        this.selected = this.entities.filter(item => item.side === 'blue' && isUnit(item));
        this.updateHud();
      }
      if (event.code === 'KeyQ') this.buy('worker');
      if (event.code === 'KeyW') this.buy('guard');
      if (event.code === 'KeyE') this.buy('tower');
    });
    for (const kind of Object.keys(cards)) byId(kind).onclick = () => this.buy(kind);
    byId('pause').onclick = () => this.togglePause();
    byId('restart').onclick = () => this.reset();
  }

  bounds(a, b) {
    return {x: Math.min(a.x,b.x), y: Math.min(a.y,b.y), width: Math.abs(a.x-b.x), height: Math.abs(a.y-b.y)};
  }

  hit(where, predicate) {
    return this.entities.filter(item => item.health > 0 && item.stock !== 0 && predicate(item) && this.canHit(where,item))
      .sort((a,b) => b.y - a.y)[0];
  }

  canHit(where, item) {
    const height = item.kind === 'tree' ? 92 : isUnit(item) ? 37 : item.kind === 'tower' ? 102 : item.radius * 3;
    const halfWidth = item.kind === 'tree' ? 34 : item.radius + 8;
    return Math.abs(where.x - item.x) < halfWidth && where.y >= item.y - height && where.y < item.y + 15;
  }

  command(where) {
    const units = this.selected.filter(isUnit);
    if (!units.length) return;
    const target = this.hit(where, item => item.side !== 'blue');
    units.forEach((unit, i) => {
      if (target?.side === 'red') unit.order = {type: 'attack', target};
      else if (target && isResource(target) && unit.kind === 'worker') unit.order = {type: 'gather', target};
      else {
        const x = where.x + (i % 4 - (Math.min(units.length,4)-1)/2)*23;
        const y = where.y + Math.floor(i/4)*22;
        unit.order = {type: 'move', target: this.validPoint(x, y)};
      }
    });
    this.marker = {...where, time: .65, hostile: target?.side === 'red'};
    if (target && isResource(target)) this.notice = 'Peões coletam e entregam recursos automaticamente.';
    this.updateHud();
  }

  validPoint(x, y) {
    x = clamp(x, 15, WIDTH - 15);
    y = clamp(y, 83, HEIGHT - 14);
    if (x > BANK_LEFT && x < BANK_RIGHT && Math.abs(y - BRIDGE) > 15) {
      x = x < (BANK_LEFT+BANK_RIGHT)/2 ? BANK_LEFT : BANK_RIGHT;
    }
    return {x, y};
  }

  canAfford(kind) {
    return Object.keys(this.resources).every(resource => this.resources[resource] >= cards[kind][resource]);
  }

  pay(kind) {
    for (const resource of Object.keys(this.resources)) this.resources[resource] -= cards[kind][resource];
  }

  buy(kind) {
    if (this.paused || this.ended || !this.canAfford(kind) || this.keep.health <= 0) return;
    if (kind === 'tower') {
      if (this.placing) this.cancelTower();
      else {
        this.placing = true;
        this.notice = 'Escolha terreno livre na margem do seu posto. Esc cancela.';
      }
    } else {
      this.pay(kind);
      const count = this.entities.filter(item => item.side === 'blue' && isUnit(item)).length;
      const recruit = this.spawn(kind, this.keep.x + 53 + count % 4 * 18, this.keep.y + 33 + count % 3 * 15, 'blue');
      this.selected = [recruit];
      this.notice = names[kind] + ' pronto para receber ordens.';
    }
    this.updateHud();
  }

  towerFits(where) {
    return where.x > 38 && where.x < BANK_LEFT-28 && where.y > 115 && where.y < HEIGHT-33
      && this.entities.every(item => item.stock === 0 || distance(where,item) > item.radius + 31);
  }

  cancelTower() {
    this.placing = false;
    this.notice = 'Posicionamento cancelado.';
    this.updateHud();
  }

  placeTower(where) {
    if (!this.towerFits(where) || !this.canAfford('tower')) return;
    this.pay('tower');
    this.selected = [this.spawn('tower', Math.round(where.x), Math.round(where.y), 'blue')];
    this.placing = false;
    this.notice = 'A torre vigia e dispara automaticamente.';
    this.updateHud();
  }

  togglePause() {
    if (this.ended) return;
    this.paused = !this.paused;
    this.drag = null;
    this.announceMatchState(this.paused ? 'Partida pausada' : '');
    this.updateHud();
  }

  announceMatchState(message) {
    byId('overlay-title').textContent = message;
    byId('restart').hidden = !this.paused && !this.ended;
    const pause = byId('pause');
    pause.hidden = this.ended;
    pause.setAttribute('aria-pressed', String(this.paused));
    describeButton(pause, this.paused ? 'Continuar' : 'Pausar', '');
  }

  move(unit, target, dt) {
    let destination = target;
    // Approach the bridge before entering the river strip, then leave on its centerline.
    const crosses = (unit.x <= BANK_LEFT && target.x > BANK_LEFT) || (unit.x >= BANK_RIGHT && target.x < BANK_RIGHT);
    if (crosses && Math.abs(unit.y - BRIDGE) > 2) {
      destination = {x: unit.x <= BANK_LEFT ? BANK_LEFT : BANK_RIGHT, y: BRIDGE};
    } else if (target.x >= BANK_RIGHT && unit.x < BANK_RIGHT && unit.x >= BANK_LEFT) {
      destination = {x: BANK_RIGHT, y: BRIDGE};
    } else if (target.x <= BANK_LEFT && unit.x > BANK_LEFT && unit.x <= BANK_RIGHT) {
      destination = {x: BANK_LEFT, y: BRIDGE};
    }
    const length = distance(unit, destination);
    if (length < .1) return;
    const step = Math.min(length, (unit.kind === 'raider' ? 51 : unit.kind === 'guard' ? 78 : 69) * dt);
    unit.x += (destination.x - unit.x) / length * step;
    unit.y += (destination.y - unit.y) / length * step;
    if (animatedUnits[unit.kind]) {
      unit.pose = 'walk';
    } else {
      unit.walk += dt;
      unit.frame = Math.floor(unit.walk * 9) % 2 + 1;
    }
    if (Math.abs(destination.x - unit.x) > 2) unit.image.setFlipX(destination.x < unit.x);
  }

  nearestEnemy(unit, range) {
    let closest;
    for (const target of this.entities) {
      if (target.health <= 0 || target.side === unit.side || target.side === 'neutral') continue;
      const dist = distance(unit,target) - target.radius;
      if (dist < range) {
        range = dist;
        closest = target;
      }
    }
    return closest;
  }

  fight(unit, target, dt) {
    const range = unit.kind === 'tower' ? 159 : unit.radius + 10;
    if (distance(unit,target) > target.radius + range) {
      if (isUnit(unit)) this.move(unit,target,dt);
      return;
    }
    if (unit.cooldown > 0) return;
    const damage = unit.kind === 'tower' ? 23 : unit.kind === 'guard' ? 20 : unit.kind === 'raider' ? 9 : 5;
    target.health -= damage;
    target.flash = .18;
    unit.cooldown = unit.kind === 'tower' ? .95 : .65;
    if (unit.kind === 'guard') {
      unit.image.setFlipX(target.x < unit.x);
      unit.swingUntil = this.elapsed + guardAttackDuration;
    } else {
      unit.strike = {x: target.x, y: target.y - 15, time: .16};
    }
  }

  gather(unit, order, dt) {
    const delivering = unit.cargo > 0;
    const target = delivering ? this.keep : order.target;
    if (target.health <= 0 || target.stock === 0) {
      unit.order = unit.cargo ? {type: 'gather', target: this.keep} : null;
      return;
    }
    if (distance(unit,target) > target.radius + unit.radius) {
      order.chopTime = 0;
      this.move(unit,target,dt);
      return;
    }
    if (delivering) {
      this.resources[unit.material] += unit.cargo;
      unit.cargo = 0;
      unit.cooldown = .45;
      if (order.target === this.keep || order.target.health <= 0 || order.target.stock === 0) unit.order = null;
    } else if (unit.cooldown <= 0) {
      if (target.kind === 'tree') {
        unit.image.setFlipX(target.x < unit.x);
        unit.pose = 'chop';
        order.chopTime = (order.chopTime ?? 0) + dt;
        if (order.chopTime < chopDuration) return;
        order.chopTime = 0;
      }
      unit.cargo = Math.min(15, target.stock);
      unit.material = target.kind === 'tree' ? 'wood' : 'gold';
      target.stock -= unit.cargo;
      if (target.kind === 'tree' && target.stock === 0) target.fallUntil = this.elapsed + .8;
    }
  }

  update(_, milliseconds) {
    if (this.paused || this.ended) return;
    const dt = Math.min(milliseconds / 1000, .05);
    this.elapsed += dt;
    if (this.elapsed >= this.nextRaid) {
      this.nextRaid += 31;
      for (const offset of [0, 32]) {
        const raider = this.spawn('raider', this.fort.x - 45, this.fort.y + 47 + offset, 'red');
        raider.rush = true;
      }
      this.notice = 'Saqueadores saíram do forte e avançam em direção à ponte.';
    }
    for (const unit of this.entities) {
      if (unit.health <= 0) continue;
      if (isResource(unit)) {
        const art = texture(unit, this.elapsed);
        if (unit.image.texture.key !== art) {
          unit.image.setTexture(art).setOrigin(art.endsWith('-fallen') ? 24/128 : .5, 114/128);
        }
        continue;
      }
      unit.cooldown -= dt;
      unit.flash -= dt;
      if (unit.strike) unit.strike.time -= dt;
      if (isUnit(unit)) {
        unit.frame = 0;
        if (animatedUnits[unit.kind]) unit.pose = 'idle';
        const order = unit.order;
        if (order?.type === 'move') {
          if (distance(unit,order.target) < 2) unit.order = null;
          else this.move(unit,order.target,dt);
        } else if (order?.type === 'gather') {
          this.gather(unit,order,dt);
        } else if (order?.type === 'attack' && order.target.health > 0) {
          this.fight(unit,order.target,dt);
        } else {
          unit.order = null;
          const range = unit.kind === 'guard' ? 88 : unit.kind === 'raider' ? 130 : 0;
          const enemy = range && this.nearestEnemy(unit,range);
          if (enemy || unit.rush) this.fight(unit,enemy || this.keep,dt);
        }
      } else if (unit.kind === 'tower') {
        const enemy = this.nearestEnemy(unit,159);
        if (enemy) this.fight(unit,enemy,dt);
      }
      unit.image.setPosition(Math.round(unit.x),Math.round(unit.y)).setDepth(Math.round(unit.y));
      if (animatedUnits[unit.kind]) this.drawUnitAnimation(unit, dt);
      else unit.image.setTexture(texture(unit));
      if (unit.flash > 0) unit.image.setAlpha(.65);
      else unit.image.setAlpha(1);
    }
    this.entities = this.entities.filter(unit => {
      if (unit.health > 0) return true;
      unit.image.destroy();
      return false;
    });
    this.selected = this.selected.filter(unit => unit.health > 0);
    this.drawEffects(dt);
    if (this.elapsed > this.nextHud) {
      this.nextHud = this.elapsed + .16;
      this.updateHud();
    }
    if (this.keep.health <= 0 || this.fort.health <= 0) {
      this.ended = true;
      this.announceMatchState(this.keep.health > 0 ? 'O vale é seu!' : 'O posto caiu');
      this.updateHud();
    }
  }

  drawUnitAnimation(unit, dt) {
    let animation = unit.pose;
    if (unit.cargo > 0) animation = unit.material === 'gold' ? 'carry-gold' : 'carry';
    if (unit.pose === 'idle' && this.elapsed < unit.swingUntil) animation = 'attack';
    if (animation !== unit.animation) {
      unit.animation = animation;
      unit.animationTime = 0;
    } else {
      unit.animationTime += dt;
    }
    const {frames, fps} = animatedUnits[unit.kind].animations[unit.animation];
    const frame = Math.floor(unit.animationTime * fps) % frames;
    unit.image.setTexture(unit.kind + '-' + unit.animation, frame);
  }

  drawEffects(dt) {
    const g = this.effects.clear();
    const s = this.selection.clear();
    for (const item of this.selected) {
      s.lineStyle(2,0xf7e6a1,.95).strokeEllipse(item.x,item.y+2,item.radius*2+11,item.radius*.72+7);
    }
    for (const item of this.entities) {
      const offset = isUnit(item) ? 41 : item.kind === 'tower' ? 112 : 146;
      if (!isResource(item) && (item.health < item.maxHealth || this.selected.includes(item))) {
        g.fillStyle(0x30272b).fillRect(item.x-15,item.y-offset,30,4);
        g.fillStyle(item.side === 'red' ? 0xe27b65 : 0xace083)
          .fillRect(item.x-14,item.y-offset+1,28*item.health/item.maxHealth,2);
      }
      if (item.strike?.time > 0) {
        const {x,y} = item.strike;
        g.lineStyle(2,0xffdda1,.9);
        if (item.kind === 'tower') g.lineBetween(item.x,item.y-66,x,y);
        g.lineBetween(x-7,y+4,x+6,y-5);
      }
    }
    if (this.marker?.time > 0) {
      this.marker.time -= dt;
      const {x,y,time,hostile} = this.marker;
      g.lineStyle(2,hostile ? 0xb3443f : 0xffe6a4,time/.65).strokeEllipse(x,y,28-time*18,16-time*10);
    }
    if (this.drag) {
      const box = this.bounds(this.drag.start,this.drag.end);
      g.fillStyle(0xfef1b7,.18).fillRect(box.x,box.y,box.width,box.height);
      g.lineStyle(1,0xfef1b7,.9).strokeRect(box.x,box.y,box.width,box.height);
    }
    if (this.placing && this.cursor) {
      const {x,y} = this.cursor;
      g.lineStyle(2,this.towerFits(this.cursor) ? 0xffe6a4 : 0xc24242,.9).strokeCircle(x,y,28);
    }
  }

  updateHud() {
    for (const resource of Object.keys(this.resources)) byId(resource).textContent = this.resources[resource];
    byId('pop').textContent = this.entities.filter(item => item.side === 'blue' && isUnit(item)).length;
    byId('selection').textContent = this.selected.length === 1 ? names[this.selected[0].kind]
      : this.selected.length > 1 ? this.selected.length + ' unidades selecionadas' : 'Campo de batalha';
    byId('hint').textContent = this.notice;
    for (const kind of Object.keys(cards)) byId(kind).disabled = this.paused || this.ended || !this.canAfford(kind);
    byId('tower').setAttribute('aria-pressed', String(this.placing));

  }
}

new Phaser.Game({
  type: Phaser.CANVAS,
  canvas,
  width: WIDTH,
  height: HEIGHT,
  pixelArt: true,
  audio: {noAudio: true},
  scene: Valley
});
