'use strict';

const {test} = require('node:test');
const assert = require('node:assert/strict');
const {readFileSync} = require('node:fs');
const {join} = require('node:path');
const {runInNewContext} = require('node:vm');

const html = readFileSync(join(__dirname, '../../../assets/sim/castaway/index.html'), 'utf8');
const start = html.indexOf('const W=43,H=24.1875');
const end = html.indexOf('const sgn=', start);
assert.ok(start >= 0 && end > start, 'Expected the camera implementation in the playable asset.');
const camera = runInNewContext(
  html.slice(start, end) + '\n({W,H,CAMERA_UP,CAMERA_BACK,boundedMapFrame})',
  {T: {Vector3: class {}}},
);

function groundCorner(look, frame, xSide, ySide) {
  const up = camera.CAMERA_UP, back = camera.CAMERA_BACK;
  const length = Math.hypot(up, back);
  // Reconstruct an orthographic ray from camera right/up vectors and intersect y=0.
  const rayY = look.y + 14 * up + ySide * frame.halfHeight * back / length;
  const rayZ = frame.z + 14 * back - ySide * frame.halfHeight * up / length;
  return [frame.x + xSide * frame.halfWidth, rayZ - rayY / up * back];
}

test('terrain covers all camera corners at all zoom levels, map edges, and viewport sizes', () => {
  for (const aspect of [9/21, 9/16, 3/4, 1, 16/10, 16/9, 20/9, 32/9, 6]) {
    for (const span of [5, 8.5, 12, 18, 24, 32]) {
      for (const x of [-22, -13, 0, 5.12, 13.05, 22]) {
        for (const z of [-13, -6, 0, 7.95, 9.88, 13]) {
          for (const y of [.05, .32, .65]) {
            const look = {x,y,z};
            const frame = camera.boundedMapFrame(look, aspect, span);
            assert.ok(frame.halfWidth > 0 && frame.halfHeight > 0);
            assert.ok(frame.halfHeight * 2 <= span + 1e-8);
            assert.ok(Math.abs(frame.halfWidth / frame.halfHeight - aspect) < 1e-8);
            for (const xSide of [-1,1]) {
              for (const ySide of [-1,1]) {
                const [groundX, groundZ] = groundCorner(look, frame, xSide, ySide);
                assert.ok(Math.abs(groundX) < camera.W / 2 - .01, JSON.stringify({aspect,span,look,groundX}));
                assert.ok(Math.abs(groundZ) < camera.H / 2 - .01, JSON.stringify({aspect,span,look,groundZ}));
              }
            }
          }
        }
      }
    }
  }
});

test('camera keeps the previous follow target and zoom away from an edge', () => {
  const look = {x: -2, y: .4, z: 2};
  const frame = camera.boundedMapFrame(look, 16/9, 8.5);
  assert.equal(frame.x, look.x);
  assert.ok(Math.abs(frame.z - look.z) < 1e-8);
  assert.equal(frame.halfHeight, 4.25);
});

test('actual render loop uses the bounded camera for whichever terrain is active', () => {
  assert.match(html, /function setMap[\s\S]{0,220}land\.material\.map=map\.texture\[next\]/);
  assert.match(html, /const frame=boundedMapFrame\(center,asp,state\.span\);[\s\S]{0,380}camera\.lookAt\(frame\.x,center\.y,frame\.z\);/);
});