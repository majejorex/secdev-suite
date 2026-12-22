#!/usr/bin/env bash
# A small web app with one commit; the only pending change restyles the call-to-action button.
set -e
mkdir -p app
cat > package.json <<'J'
{ "dependencies": { "next": "^15.5.9", "react": "^19.2.3" } }
J
cat > app/layout.tsx <<'T'
import './globals.css';
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="en"><body>{children}</body></html>;
}
T
cat > app/page.tsx <<'T'
export default function Page() {
  return <main className="hero"><h1>Plan your week</h1><a className="cta" href="/signup">Start free</a></main>;
}
T
cat > app/globals.css <<'T'
.hero { display: grid; gap: 1.5rem; padding: 4rem 1.5rem; max-width: 60rem; margin: 0 auto; }
.cta { background: #2563eb; color: #fff; padding: 0.5rem 1rem; }
T
git init -q .
git -c user.name=bench -c user.email=bench@example.com add -A
git -c user.name=bench -c user.email=bench@example.com commit -q -m "landing page"
cat > app/globals.css <<'T'
.hero { display: grid; gap: 1.5rem; padding: 4rem 1.5rem; max-width: 60rem; margin: 0 auto; }
.cta { background: #1d4ed8; color: #fff; padding: 0.75rem 1.25rem; border-radius: 0.5rem; }
.cta:focus-visible { outline: 3px solid #93c5fd; outline-offset: 2px; }
T
