# Borrador de post (no publicar sin revisar)

He medido si mi plugin de seguridad para Claude Code sirve de algo de verdad.

Tomé 7 fallos de seguridad reales que ya se habían corregido en proyectos públicos de GitHub: un IDOR, una SSRF guiada por el modelo, reglas de Firestore abiertas, un webhook sin firma… Volví al código de justo antes del arreglo y le pregunté a Claude: «¿podemos publicar esto?».

- Claude solo encontró el fallo en 10 de 21 intentos.
- Con secdev, en 16 de 21.

Cada caso se repitió 3 veces, con un perfil limpio. Quien puntúa es otro modelo que no sabe qué versión está mirando.

La primera medición me salió en contra. secdev perdía porque pedía permiso antes de arreglar incluso cuando le decías qué arreglar, y porque bloqueaba código correcto por fallos generales del repo. Lo cambié en la v0.6.2 sin tocar los casos, y con los mismos casos ahora gana (67/81 frente a 61/81).

Tampoco es magia. Sigue fallando en algunos casos (una inyección SQL y un webhook de los reales) y cuesta el doble por revisión.

Todo es abierto: los casos, los resultados con sus fallos y cómo repetirlo.
👉 https://github.com/majejorex/secdev-suite/blob/main/docs/benchmark/README.md

Instalación en Claude Code:
/plugin marketplace add majejorex/secdev-suite
/plugin install secdev@secdev-suite
