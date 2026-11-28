const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');
const { createDemoAccess } = require('../src/demo-access');

test('Railway demo refuses to start without a suitable password', () => {
  assert.equal(createDemoAccess({}), null);
  assert.throws(() => createDemoAccess({ RAILWAY_ENVIRONMENT_ID: 'test' }), /DEMO_PASSWORD/);
  assert.throws(() => createDemoAccess({ DEMO_MODE: '1', DEMO_PASSWORD: 'short' }), /DEMO_PASSWORD/);
});

test('demo gate covers search, direct facility links and static pages', async (t) => {
  const password = 'demo-test-only-password';
  const repo = require('../src/facility-repository');
  t.mock.method(repo, 'getFacilityRows', async () => []);
  t.mock.method(repo, 'getFacilityDetail', async () => ({
    facility: {
      facility_name: 'Sample facility',
      city: 'Easton',
      state_code: 'PA',
      primary_website: 'https://sample.example/'
    },
    areas: [],
    contacts: [],
    scoreRows: [{ rating: 'high', reason_label: 'Sample reason', source_url: 'https://evidence.example/' }]
  }));

  const previous = process.env.DEMO_PASSWORD;
  const previousMode = process.env.DEMO_MODE;
  process.env.DEMO_MODE = '1';
  process.env.DEMO_PASSWORD = password;
  let app;
  try {
    app = require('../src/app');
  } finally {
    if (previous === undefined) delete process.env.DEMO_PASSWORD;
    else process.env.DEMO_PASSWORD = previous;
    if (previousMode === undefined) delete process.env.DEMO_MODE;
    else process.env.DEMO_MODE = previousMode;
  }

  const server = app.listen(0, '127.0.0.1');
  t.after(() => new Promise((resolve) => server.close(resolve)));
  await once(server, 'listening');
  const origin = 'http://127.0.0.1:' + server.address().port;
  const auth = (credential) => ({ Authorization: 'Basic ' + Buffer.from(credential).toString('base64') });

  for (const path of ['/', '/facilities/4002', '/saved-leads.html', '/styles.css']) {
    const blocked = await fetch(origin + path);
    assert.equal(blocked.status, 401);
    assert.match(blocked.headers.get('www-authenticate'), /^Basic /);
    assert.equal(blocked.headers.get('cache-control'), 'private, no-store');
    await blocked.text();
  }
  assert.equal(repo.getFacilityDetail.mock.callCount(), 0);

  const wrong = await fetch(origin + '/facilities/4002', { headers: auth('demo:wrong') });
  assert.equal(wrong.status, 401);
  await wrong.text();

  const detail = await fetch(origin + '/facilities/4002', { headers: auth('demo:' + password) });
  assert.equal(detail.status, 200);
  assert.equal(detail.headers.get('x-robots-tag'), 'noindex, nofollow');
  const html = await detail.text();
  assert.match(html, /Demo · Sample data/);
  assert.match(html, /Sample website unavailable/);
  assert.match(html, /Sample reason/);
  assert.doesNotMatch(html, /href="https:\/\/(?:sample|evidence)\.example/);

  const css = await fetch(origin + '/styles.css', { headers: auth('demo:' + password) });
  assert.equal(css.status, 200);
  assert.equal(css.headers.get('cache-control'), 'private, no-store');
  await css.text();
});
