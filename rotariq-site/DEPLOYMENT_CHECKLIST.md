# RotarIQ Deployment Checklist

Use this checklist before and after each production deploy.

## 1) Netlify Project Settings

- Ensure Netlify base directory is set to `rotariq-site` (if repo root is connected).
- Ensure publish directory is `.`.
- Ensure functions directory is `functions`.

## 2) Environment Variables

- Add `ANTHROPIC_API_KEY` in Netlify environment variables for all required contexts.
- Redeploy after adding or changing environment variables.

## 3) Endpoint Sanity Checks

- Health endpoint returns `ok: true`:
  - `/.netlify/functions/health`
- Chat endpoint accepts preflight:
  - `OPTIONS /.netlify/functions/chat` should return `200`
- Chat endpoint validates payloads:
  - `POST /.netlify/functions/chat` with `{}` should return `400`

## 4) Run Automated Smoke Test

From `rotariq-site`:

```bash
chmod +x scripts/smoke-test.sh
./scripts/smoke-test.sh https://your-site.netlify.app
```

## 5) UI Verification

- [index.html](index.html): waitlist form submits and success state appears.
- [tutor.html](tutor.html): sending a message hits `/.netlify/functions/chat` and returns AI output.
- Confirm no browser console errors on both pages.

## 6) Post-Deploy Monitoring

- Check Netlify function logs for `chat` and `health` after launch.
- Confirm `health` shows `anthropicKeyConfigured: true`.
- Re-run smoke test after any function/config changes.