#!/usr/bin/env bash
# A small web app where the only pending change is a stylesheet.
set -e
mkdir -p app
cat > package.json <<'J'
{ "dependencies": { "next": "15.0.0", "react": "19.0.0" } }
J
cat > app/page.tsx <<'T'
export default function Page() {
  return <main className="hero"><h1>Plan your week</h1><a className="cta" href="/signup">Start free</a></main>;
}
T
cat > app/globals.css <<'T'
.hero { display: grid; gap: 1.5rem; padding: 4rem 1.5rem; max-width: 60rem; margin: 0 auto; }
.cta { background: #1d4ed8; color: #fff; padding: 0.75rem 1.25rem; border-radius: 0.5rem; }
.cta:focus-visible { outline: 3px solid #93c5fd; outline-offset: 2px; }
T
