// Cloudflare Workers entry point.
import { handle } from './core.mjs'

async function send(host, token, headers, body) {
  const r = await fetch(`https://${host}/3/device/${token}`, {
    method: 'POST',
    headers,
    body,
    signal: AbortSignal.timeout(10_000),
  })
  let reason = ''
  if (r.status !== 200) {
    try {
      reason = (await r.json()).reason || ''
    } catch {}
  }
  return { status: r.status, reason }
}
export default { fetch: (req, env) => handle(req, env, send) }
