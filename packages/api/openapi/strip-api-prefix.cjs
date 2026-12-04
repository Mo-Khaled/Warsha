/**
 * orval input transformer: the spec's paths start with /api, but the client's
 * baseURL already ends in /api (same as the Flutter app's ApiConstants.baseUrl).
 * Strip the prefix so generated URLs are '/Auth/login', not '/api/Auth/login'.
 */
module.exports = (spec) => ({
  ...spec,
  paths: Object.fromEntries(
    Object.entries(spec.paths ?? {}).map(([path, item]) => [path.replace(/^\/api(?=\/)/, ''), item]),
  ),
});
