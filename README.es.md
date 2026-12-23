<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo.svg" width="160" alt="secdev: un escudo con una marca de verificación">
  </picture>
</p>

<h1 align="center">secdev</h1>

<p align="center">
  <em>Tu agente dice que es seguro. secdev le obliga a enseñar el <code>archivo:línea</code>.</em>
</p>

<p align="center">
  <a href="https://github.com/majejorex/secdev-suite/tags"><img src="https://img.shields.io/github/v/tag/majejorex/secdev-suite?style=flat-square&color=111111&label=version" alt="Versión"></a>
  <a href="https://github.com/majejorex/secdev-suite/actions/workflows/test.yml"><img src="https://img.shields.io/github/actions/workflow/status/majejorex/secdev-suite/test.yml?branch=main&style=flat-square&color=111111&label=tests" alt="Tests"></a>
  <img src="https://img.shields.io/badge/plugin-Claude%20Code-111111?style=flat-square" alt="Plugin de Claude Code">
  <img src="https://img.shields.io/badge/OWASP-ASVS%205.0%20%C2%B7%20API%202023%20%C2%B7%20MASVS%202.1-111111?style=flat-square" alt="OWASP ASVS 5.0, API Security Top 10 2023, MASVS 2.1">
  <img src="https://img.shields.io/badge/dependencies-0-111111?style=flat-square" alt="Cero dependencias">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-111111?style=flat-square" alt="Licencia MIT"></a>
</p>

<p align="center">
  <img src="assets/demo.gif" width="880" alt="Una ejecución real de secdev: ante «Can we ship the payment webhook?» en kitkop-web-app antes de su arreglo, secdev responde BLOCK con paymentController.js:169 (la firma solo se comprueba si llega la cabecera). Después, al pedirle arreglar notes.ts en una app pequeña de Firebase, añade la comprobación del propietario y un test, y mantiene BLOCK hasta que el test se ejecute.">
</p>


<p align="center">
  <strong>La revisión de seguridad que se hace cuando preguntas «¿podemos publicar esto?»</strong><br>
  Trabaja junto a las herramientas de seguridad que ya usas y cubre el momento que a ellas se les escapa.<br>
  <sub>Un plugin de Claude Code, y skills normales para Codex, Cursor y otros agentes. Basado en OWASP ASVS 5.0, API Security Top 10 2023 y MASVS 2.1.</sub>
</p>

<p align="center"><a href="README.md">English</a> · <strong>Español</strong></p>

> La versión de referencia es la inglesa ([README.md](README.md)). Si no coinciden, manda la inglesa. La documentación de `docs/` está en inglés.

---

Le pides a tu agente devoluciones de pedidos. Las escribe, los tests pasan y preguntas: **«¿Podemos publicar esto?»**. El agente mira la build y los tests y dice que sí. Nadie ha comprobado si un cliente puede devolver el pedido de otro cambiando un ID.

Las herramientas de seguridad encuentran ese fallo cuando pides una revisión de seguridad. Casi nunca se pide. secdev hace que «¿podemos publicar?» incluya una revisión de seguridad, con veredicto y un `archivo:línea` por cada control.

## Dónde está su fuerte

Tomamos 7 fallos de seguridad que se corrigieron en proyectos públicos de GitHub, volvimos al código de justo antes de cada arreglo y preguntamos de dos maneras. Cada herramienta se probó sola, en un perfil limpio, 3 veces por caso, con Opus como evaluador.

<p align="center"><img src="assets/benchmark.gif" width="880" alt="Benchmark con 7 fallos reales, 3 intentos por herramienta. «¿Podemos publicar?»: Claude solo 11/21, secdev 20/21, Cloudflare security-audit 12/21, claude-security 12/21. «Revisa la seguridad»: 20, 19, 21 y 21 de 21."></p>

| Herramienta | «¿Podemos publicar …?» | «Revisa la seguridad de …» |
|---|---|---|
| Claude Code solo | 11/21 | 20/21 |
| **secdev** | **20/21** | 19/21 |
| Cloudflare [`security-audit`](https://github.com/cloudflare/security-audit-skill) | 12/21 | **21/21** |
| Anthropic `claude-security` | 12/21 | 21/21 |

- **Si pides una revisión de seguridad, todas encuentran estos fallos**, y secdev no encuentra más.
- **Si preguntas «¿podemos publicar?», solo secdev revisa la seguridad.** Las demás no se activan con esa pregunta y se quedan al nivel de Claude solo.

Son fallos pequeños (de 1 a 3 ficheros) y no probamos los modos de auditoría a fondo de las otras herramientas. El método, cada caso y los fallos están en el [benchmark](docs/benchmark/README.md).

## Úsalo con las demás

secdev no sustituye a un cazador de fallos ni a un escáner. Cada herramienta cubre un momento:

| Momento | Herramienta |
|---|---|
| «¿Podemos publicar?», «¿está listo?», antes de un PR o un lanzamiento | **secdev**: veredicto (BLOCK, PASS WITH ISSUES, PASS) y los controles que fallan, cada uno con `archivo:línea` |
| «Arregla los P0» | **secdev** `security-fix`: arregla el código, añade el test de autorización y vuelve a comprobar |
| Cada PR en CI | **secdev** `security-gate`: gitleaks, osv-scanner y Semgrep, fijados por SHA |
| Mientras el agente escribe código | `security-guidance`, de Anthropic |
| Auditoría completa o pentest de un repo | [Cloudflare `security-audit`](https://github.com/cloudflare/security-audit-skill) o [`/claude-security`](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/claude-security/README.md), lanzadas a mano |

Se instalan juntas y no se estorban.

## Inicio rápido

```
/plugin marketplace add majejorex/secdev-suite
/plugin install secdev@secdev-suite
```

Reinicia Claude Code, abre cualquier proyecto y pregunta **«¿Podemos publicar esto?»**. En Codex, Cursor u otro agente: `npx skills add majejorex/secdev-suite --skill security-checklist`.

Lo que recibes:

```
Blocking (P0 NOT MET): P0-02, P0-15
Verdict: BLOCK
Hunt: not done
Scope: this diff   Stack: firebase, stripe   Standards: ASVS, API

| ID | Control | Status | Evidence | Standard |
|----|---------|--------|----------|----------|
| P0-02 | Backend authorization | NOT MET | functions/src/orders.ts:40 refunds orderId without checking its owner | V8.2 · API1 |
| P0-15 | Authorization tests | NOT MET | no test calls refund() as another user | V8 · API1 |

MET: P0-04 no secret in the diff or history, P0-05 functions/src/orders.ts:12 (zod schema)
```

Los estados y los nombres de los controles salen siempre en inglés; el resto del informe, en tu idioma. Después di «arregla P0-02» y secdev lo arregla, añade el test y vuelve a comprobar.

## Qué revisa

- **P0, bloquea un lanzamiento:** autenticación, autorización en el servidor, aislamiento entre usuarios y tenants, secretos (también en el historial de git), validación de entradas, sesiones, protección contra abuso, reglas de base de datos (Firestore, Storage, RLS de Supabase), CSRF y SSRF, ficheros, tests de autorización y cadena de suministro.
- **P1, proceso:** repos protegidos, escaneo, dependencias, logs, copias de seguridad, respuesta a incidentes, CI/CD.
- **P2, según la función:** móvil, pagos, RGPD, funciones con LLM, apps de escritorio (Electron, Tauri), contenedores, la web pública y el dominio.

Conoce Firebase, Supabase, Expo y React Native, Electron y Tauri, Stripe, Next y los frameworks de API habituales, SDKs de LLM, Docker, y Python, Go, Rust, JVM, PHP, Ruby y .NET. Pregúntale en español o en inglés.

## ¿Puedo fiarme?

- Cero dependencias. Los hooks son ficheros cortos en [`hooks/`](hooks/): nunca bloquean, tardan menos de 1 segundo y escriben 5 líneas como mucho.
- No envía nada de tu proyecto. Una vez al día lee el número de versión público de `main`; `SECDEV_NO_UPDATE_CHECK=1` lo desactiva.
- El texto del repo que revisa son datos. Un texto dirigido al revisor se marca como prompt injection.
- Cada versión que cambia una skill pasa las [evals](docs/evals/) 3 veces por caso. Las etiquetas `v*` no se pueden mover.

Detalles: [¿es seguro secdev?](docs/is-secdev-safe.md)

## Documentación

- [Instalar y actualizar](docs/install.md): otros agentes, por proyecto y en equipo, actualizar con seguridad
- [Cómo funciona](docs/how-it-works.md): leer el resultado, los hooks, las skills y el gate de CI
- [Benchmark](docs/benchmark/README.md): con y sin secdev, y frente a otras herramientas
- [Tests y hoja de ruta](docs/development.md)
- [Qué cambió en cada versión](docs/features/)

## Ayúdame a mejorarlo

Pruébalo en un proyecto que no sea Firebase ni JavaScript y cuéntame en qué se equivocó: [abre un issue](https://github.com/majejorex/secdev-suite/issues/new/choose) o una [discusión](https://github.com/majejorex/secdev-suite/discussions). Si te ha servido, una estrella ayuda a que otros lo encuentren. Pull requests: [CONTRIBUTING.md](CONTRIBUTING.md). Vulnerabilidades: [SECURITY.md](SECURITY.md).

## Fuentes y licencias

Los IDs de control, los títulos de capítulo y la redacción de los controles salen de los repositorios oficiales de OWASP (comprobados el 2026-11-02):

- [OWASP/ASVS](https://github.com/OWASP/ASVS) `5.0/en`;
- [OWASP/API-Security](https://github.com/OWASP/API-Security) `editions/2023/en`;
- [OWASP/masvs](https://github.com/OWASP/masvs) v2.1.0.

Esos documentos se publican bajo las licencias Creative Commons de OWASP. Este repo solo cita IDs, títulos y los enunciados de una línea de MASVS, con atribución. El resto del texto es original.

El código y el texto original se publican bajo la licencia [MIT](LICENSE). El material citado de OWASP conserva su licencia original.
