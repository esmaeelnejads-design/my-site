/* Savisman service worker: keeps images, fonts, CSS and JS in the browser after the first successful load,
   so a slow or unstable connection only has to fetch each file once. */
var V = 'sv-v1';
self.addEventListener('install', function (e) { self.skipWaiting(); });
self.addEventListener('activate', function (e) {
  e.waitUntil(caches.keys().then(function (keys) {
    return Promise.all(keys.filter(function (k) { return k !== V; }).map(function (k) { return caches.delete(k); }));
  }).then(function () { return self.clients.claim(); }));
});
function timeout(ms, p) {
  return new Promise(function (resolve, reject) {
    var t = setTimeout(function () { reject(new Error('timeout')); }, ms);
    p.then(function (v) { clearTimeout(t); resolve(v); }, function (err) { clearTimeout(t); reject(err); });
  });
}
self.addEventListener('fetch', function (e) {
  var r = e.request;
  if (r.method !== 'GET') return;
  var u = new URL(r.url);
  if (u.origin !== self.location.origin) return;
  var path = u.pathname;
  if (/\.(jpg|jpeg|png|svg|woff2?|css|js)$/i.test(path)) {
    /* files that rarely change: use the saved copy first, fetch only if we do not have it */
    e.respondWith(caches.open(V).then(function (c) {
      return c.match(r).then(function (hit) {
        if (hit) return hit;
        return fetch(r).then(function (res) {
          if (res && res.ok) c.put(r, res.clone());
          return res;
        });
      });
    }));
  } else if (r.mode === 'navigate' || /\.html$/i.test(path) || /dates\.json$/i.test(path)) {
    /* pages and dates: try the network first, but if it is too slow use the last saved copy */
    e.respondWith(caches.open(V).then(function (c) {
      return timeout(8000, fetch(r)).then(function (res) {
        if (res && res.ok) c.put(r, res.clone());
        return res;
      }).catch(function () {
        return c.match(r).then(function (hit) { return hit || fetch(r); });
      });
    }));
  }
});
