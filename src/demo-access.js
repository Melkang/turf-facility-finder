const { createHash, timingSafeEqual } = require('node:crypto');

function digest(value) {
  return createHash('sha256').update(value).digest();
}

function createDemoAccess(env = process.env) {
  if (env.DEMO_MODE !== '1' && !env.RAILWAY_ENVIRONMENT_ID) return null;

  const password = env.DEMO_PASSWORD;
  if (!password || password.trim().length < 16) {
    throw new Error('Demo access requires a DEMO_PASSWORD of at least 16 characters.');
  }
  const expected = digest(`demo:${password}`);

  return (request, response, next) => {
    response.set({
      'Cache-Control': 'private, no-store',
      'X-Robots-Tag': 'noindex, nofollow'
    });

    const encoded = /^Basic ([A-Za-z0-9+/]+={0,2})$/i.exec(request.get('Authorization') || '')?.[1];
    if (encoded && timingSafeEqual(digest(Buffer.from(encoded, 'base64')), expected)) {
      return next();
    }

    return response
      .set('WWW-Authenticate', 'Basic realm="Turf Facility Finder Demo", charset="UTF-8"')
      .status(401)
      .type('text/plain')
      .send('Sign in to view the Turf Facility Finder demo.');
  };
}

module.exports = { createDemoAccess };
