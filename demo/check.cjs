// Run after the release JS build. Cross-check the foreign interface.
const assert = require('node:assert/strict');
const { probe } = require('../_build/js/release/build/bridge/bridge.js');
const inspect = input => JSON.parse(probe(JSON.stringify(input)));
const basic = inspect([4, 2, [[0, 0, 0, 0, 2, 2], [2, 0, 1, 0, 2, 2]]]);
assert.deepEqual(basic.wall.regions, [
  {x:1, y:0, w:1, h:2, owners:[0,1]},
  {x:3, y:0, w:1, h:2, owners:[]}
]);
assert.equal(basic.wall.missing, '2');
assert.equal(basic.wall.multiple, '2');
assert.equal(basic.source.single, '8');
assert.deepEqual(basic.shifted, [{tile:1,dx:1,dy:0}]);
assert.equal(inspect([1,1,[[0,0,0,0,0,1]]]), null);
const end = inspect([1000000, 1000000, []]);
assert.equal(end.wall.missing, '1000000000000');
console.log('Release bridge checks passed');
