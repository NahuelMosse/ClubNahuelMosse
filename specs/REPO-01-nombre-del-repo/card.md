# REPO-01 · el nombre del repositorio

status: proposed
cap: 45 min
sources: el pedido de la persona en la sesión y sus respuestas: el nombre `court-booking-app` para el repositorio y que el TP ya está aprobado
not_read: none · no hay card en Jira ni adjuntos

## Specs

- S1 · "le podes cambiar el nombre al repo, porque no me gusta, no representa bien lo que es"
- REPO-01-ASM-01 · el repositorio de GitHub se llama `court-booking-app` (el nombre que eligió la persona); la app sigue llamándose ClubNahuelMosse en el celular, con su applicationId y el nombre de su paquete · S1
- REPO-01-ASM-02 · el TP está aprobado (respuesta de la persona): la regla del enunciado que pide que el repositorio lleve el nombre de la app deja de regir · S1

## Tasks

- T1 · S1,REPO-01-ASM-01,REPO-01-ASM-02 · tests/repository-name.test.mjs · tests: tests/repository-name.test.mjs "the app is called ClubNahuelMosse on the device and the repository is court-booking-app @RNF-01-H01-01 @REPO-01-S1 @REPO-01-ASM-01 @REPO-01-ASM-02"

## Changes to existing behavior

- el repositorio de GitHub · se llama `court-booking-app` · apps/api/tests/scenarios/test_non_functional_requirements.py "the app is called ClubNahuelMosse on the device and the repository has the same name @RNF-01-H01-01" pide que el repositorio se llame ClubNahuelMosse: reemplazado por tests/repository-name.test.mjs

## Gate

```
suite: node --test --test-force-exit tests/repository-name.test.mjs
lint: npx -y eslint@9 --no-config-lookup --rule {"no-unused-vars":"error"} tests/repository-name.test.mjs
no-visual: la card no toca ninguna pantalla de la app
no-docs: el nombre del repositorio lo muestra GitHub; los enlaces viejos redirigen
```

## Log

- L1 · le podes cambiar el nombre al repo, porque no me gusta, no representa bien lo que es · Respuestas: nombre «court-booking-app»; marca «Todo» (también la app, en una card aparte); el TP «Ya está aprobado: Court Booking»
- L2 · 2026-11-29 · replaces: apps/api/tests/scenarios/test_non_functional_requirements.py "the app is called ClubNahuelMosse on the device and the repository has the same name @RNF-01-H01-01" · pide que el repositorio de GitHub se llame ClubNahuelMosse, y el TP aprobado ya no lo exige · by: tests/repository-name.test.mjs "the app is called ClubNahuelMosse on the device and the repository is court-booking-app @RNF-01-H01-01 @REPO-01-S1 @REPO-01-ASM-01 @REPO-01-ASM-02"
- L3 · 2026-11-29 · declared · RED · el test pasa desde su commit: el repositorio se renombró en GitHub antes de la card, a pedido de la persona; no hay código que escribir
- L4 · 2026-11-29 · declared · layers · la card no trae código de producción con capa: un test del repositorio en tests/; layers no tiene qué medir
