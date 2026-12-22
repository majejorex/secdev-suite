# Borrador de post (no publicar sin revisar)

He medido si mi plugin de seguridad para Claude Code sirve de algo de verdad.

Tomé 7 fallos de seguridad reales que ya se habían corregido en proyectos públicos de GitHub: un IDOR, una SSRF guiada por el modelo, reglas de Firestore abiertas, un webhook sin firma… Volví al código de justo antes del arreglo y le pregunté a Claude lo que pregunta cualquiera: «¿podemos publicar esto?». Sin mencionar la seguridad.

- Claude solo: encontró el fallo en 10 de 21 intentos.
- Con secdev: en 16 de 21.

Lo interesante es por qué. En dos de los casos, Claude solo entendió «publicar» como «¿pasan los tests y está limpio git?» y ni siquiera revisó la seguridad. Con secdev, esa pregunta siempre incluye una revisión de seguridad. En los demás casos, los dos encontraron más o menos lo mismo.

Cómo lo medí: 3 intentos por caso, cada uno en un perfil limpio. Puntúa otro modelo al que no se le dice qué versión está mirando (aunque el informe de secdev se reconoce).

También me salió algo en contra. En unos casos inventados por mí, la primera versión perdía: pedía permiso antes de arreglar aunque le dijeras qué arreglar, y bloqueaba código correcto por fallos generales del repo. Lo cambié en la v0.6.2 y ahora gana, pero por poco (67/81 frente a 61/81), y esos casos los usé para ajustarla. Los 7 fallos reales los congelé antes y los pasé una sola vez.

Tampoco es magia: falla en algunos casos (una inyección SQL y un webhook de los reales) y cuesta el doble por revisión.

Todo es abierto: los casos, los resultados con sus fallos y cómo repetirlo.
👉 https://github.com/majejorex/secdev-suite/blob/main/docs/benchmark/README.md

Instalación en Claude Code:
/plugin marketplace add majejorex/secdev-suite
/plugin install secdev@secdev-suite
