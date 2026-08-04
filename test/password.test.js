const test = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');

test('password hashes cannot be verified with a different password', async () => {
  const hash = await bcrypt.hash('Admin@123', 10);
  assert.equal(await bcrypt.compare('Admin@123', hash), true);
  assert.equal(await bcrypt.compare('WrongPassword', hash), false);
});
