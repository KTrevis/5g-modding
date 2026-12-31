// Midnight in Paris, matching the Discord announcement.
const launch = Date.parse('2026-12-31T23:00:00Z');

const repository = 'https://github.com/KTrevis/5g-modding';
let publicUntil = 0;

async function showSource(request, env) {
  const page = await env.ASSETS.fetch(request);
  if (request.method !== 'GET' || !page.ok || !page.headers.get('Content-Type')?.startsWith('text/html')) return page;
  // Never send GitHub credentials or visitor headers. Keep the wiki available on failure.
  if (Date.now() >= publicUntil) {
    try {
      const result = await fetch(repository, {
        method: 'HEAD', redirect: 'manual', signal: AbortSignal.timeout(2000),
        headers: { 'User-Agent': 'K5-Wiki' },
      });
      if (result.status !== 200) return page;
      publicUntil = Date.now() + 300000;
    } catch {
      return page;
    }
  }
  const response = new Response(page.body, page);
  response.headers.delete('ETag');
  response.headers.set('Cache-Control', 'no-store');
  return new HTMLRewriter().on('header a.github', {
    element(link) {
      link.setAttribute('href', repository);
      link.removeAttribute('hidden');
    },
  }).transform(response);
}

export default {
  async fetch(request, env) {
    const remaining = launch - Date.now();
    const path = new URL(request.url).pathname;
    if (remaining <= 0) return showSource(request, env);

    // Only serve the existing guide before launch, including on preview hosts.
    const headers = { 'Cache-Control': 'no-store' };
    if (!/^\/(?:$|(?:_astro|locations|modding|navdex|pagefind|phenomena|pokedex|qol|quality-of-life|sprites|trading|vs-seeker)(?:\/|$)|(?:404.html|index.html|favicon.svg|field-guide.woff2|sitemap[-\w]*\.xml)$)/.test(path)
        || /%2f|%5c|\/\//i.test(path)) {
      return new Response('Not found', { status: 404, headers });
    }
    const asset = await env.ASSETS.fetch(request);
    if (!asset.headers.get('Content-Type')?.startsWith('text/html')) return asset;
    const response = new Response(asset.body, asset);
    response.headers.set('Cache-Control', 'no-store');
    response.headers.delete('ETag');
    return new HTMLRewriter().on('a[href="/download/"]', {
      element(link) {
        link.setAttribute('style', 'display:none');
        link.after(`<script>setTimeout(() => document.querySelector('a[href="/download/"]').style.removeProperty('display'), ${remaining})</script>`, { html: true });
      },
    }).transform(response);
  },
};
