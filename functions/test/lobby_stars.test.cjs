const {test} = require("node:test");
const assert = require("node:assert/strict");
const {advanceLobbyStars, pickLobbyStar, LOBBY_ROOMS} = require("../lib/lobby_stars");
const next = (state, current, v2=true, rng=()=>0) => advanceLobbyStars(state,current,v2,rng);
test("initial, same cycle, and next cycle retain existing placement", () => {
  const a=next(undefined,100);
  assert.equal(a.stars.length,1);
  assert.deepEqual(next(a,100),a);
  const b=next(a,101);
  assert.equal(b.stars.length,2);
  assert.deepEqual(b.stars[0],a.stars[0]);
});
test("remaining pool caps at five and a pickup does not instantly refill", () => {
  const a=next(next(undefined,100),150);
  assert.equal(a.stars.length,5);
  assert.equal(new Set(a.stars.map(s=>s.roomId)).size,5);
  a.stars.shift();
  assert.equal(next(a,150).stars.length,4);
  assert.equal(next(a,151).stars.at(-1).slot,151);
});
test("each of floors 4 and 5 can be selected by the updated client", () => {
  for(const room of ["floor4-lobby","floor5-lobby"]){
    assert.equal(next(undefined,100,true,()=>(LOBBY_ROOMS.indexOf(room)+.5)/LOBBY_ROOMS.length).stars[0].roomId,room);
  }
  assert.notEqual(next(undefined,100,false,()=>.999).stars[0].roomId,"floor5-lobby");
});
test("claims match both room and slot, and prior pickup cannot repeat", () => {
  const a=next(next(undefined,100),101);
  const first=a.stars[0];
  assert.equal(pickLobbyStar(a.stars,"dorm",first.slot,101,false),undefined);
  assert.deepEqual(pickLobbyStar(a.stars,first.roomId,first.slot,101,false),first);
  assert.equal(pickLobbyStar(a.stars.slice(1),first.roomId,first.slot,101,false),undefined);
  assert.equal(pickLobbyStar(a.stars,"dorm",null,101,true).slot,101);
});
test("migration preserves an old active star and does not restore an old claimed star", () => {
  const state={activeHour:100,activeSlot:100,activeRoomId:"floor3-lobby"};
  assert.deepEqual(next(state,100).stars,[{slot:100,roomId:"floor3-lobby"}]);
  const claimed={...state,activeSlot:null,activeRoomId:null};
  assert.equal(next(claimed,100).stars.length,0);
  assert.deepEqual(next(claimed,101).stars.map(s=>s.slot),[101]);
});