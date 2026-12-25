<p align="center"><a href="../../README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.hi.md">हिन्दी</a> · <b>Español</b> · <a href="README.fr.md">Français</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a></p>

<p align="center"><img src="../../site/assets/icon.png" alt="Icono de la aplicación LiveBridge" width="144"></p>

<h1 align="center">LiveBridge</h1>

<p align="center"><strong>LiveBridge es una aplicación gratuita y de código abierto para la barra de menús de macOS que te permite hablar por voz con Claude Code: GPT-Live lleva la conversación con tu plan de ChatGPT, y tu sesión abierta de Claude Code hace el trabajo.</strong></p>

<p align="center">Para quienes usan Claude Code en un Mac con Apple Silicon y tienen un plan de ChatGPT cuyo Codex incluye voz.</p>

<p align="center">
  <a href="https://github.com/getLiveBridge/LiveBridge/actions/workflows/ci.yml"><img src="https://github.com/getLiveBridge/LiveBridge/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/getLiveBridge/LiveBridge"><img src="https://api.scorecard.dev/projects/github.com/getLiveBridge/LiveBridge/badge" alt="OpenSSF Scorecard"></a>
  <a href="https://www.bestpractices.dev/projects/16502"><img src="https://www.bestpractices.dev/projects/16502/badge" alt="OpenSSF Best Practices"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B%20%C2%B7%20Apple%20Silicon-lightgrey.svg" alt="Plataforma: macOS 14+ en Apple Silicon">
</p>

<p align="center">
  <a href="https://getlivebridge.com">getlivebridge.com</a> ·
  <a href="#inicio-rápido">Inicio rápido</a> ·
  <a href="#instalación">Instalación</a> ·
  <a href="#cómo-se-compara-livebridge">Comparación</a> ·
  <a href="#preguntas-frecuentes">Preguntas frecuentes</a> ·
  <a href="#uso">Uso</a> ·
  <a href="#facturación-bajo-control-por-diseño">Facturación</a> ·
  <a href="#privacidad">Privacidad</a> ·
  <a href="#limitaciones-conocidas">Limitaciones</a> ·
  <a href="#contribuir">Contribuir</a>
</p>

La aplicación mantiene lista una línea de voz GPT-Live a través de la Codex CLI de OpenAI
(`codex app-server`) con tu inicio de sesión de ChatGPT, sin clave de API. La voz es la recepción:
conversa, pregunta qué quieres decir y pasa el trabajo real a tu sesión de Claude Code mediante un
pequeño mod de Claude Code, `livebridge`. Claude hace el trabajo con su propio modelo, sus
herramientas y su modo de permisos, y la voz te cuenta el resultado. La voz también sigue lo que
escribes en la sesión y lo que responde Claude, así que puedes alternar entre hablar y escribir.

*El texto en inglés es el canónico ([README.md](../../README.md)); esta traducción puede ir por detrás.*

**Una conversación, no un dictado.** GPT-Live escucha mientras habla: interrúmpelo y se detiene para
oírte; piensa en voz alta y puede soltar un breve «ajá». **La línea se cierra cuando la conversación
se calla:** OpenAI cobra la voz por minuto, así que tras un rato de silencio que fijas en
[Ajustes](guide.es.md#ajustes) (20 segundos por defecto) la línea se cierra y se abre de nuevo
cuando hablas, con la conversación donde la dejaste. El silencio antes del cierre se cobra, igual
que la espera de hasta 2 minutos a la respuesta de Claude tras un traspaso; **Mute** no cierra la
línea, así que no ahorra minutos ([Facturación](#facturación-bajo-control-por-diseño)).

- **Los turnos de Claude van al trabajo.** Pregunta «¿qué querías decir?» o «¿cuál es el riesgo de
  B?» y a la voz se le indica responder desde la conversación que comparte con la sesión, así que la
  pregunta no inicia un turno de Claude. Cuando has decidido, le pasa la petición a Claude; una
  pregunta que necesita el código sigue yendo a Claude. Cuando a la voz le falta parte de la sesión,
  la línea pide aparte un breve resumen, escrito por el modelo elegido en Ajustes (Haiku 5.5 por
  defecto) (mientras **Pause sync** está activado, solo cuando no tiene ningún resumen).
- **La petición son tus propias palabras.** Diga lo que diga la voz, la petición que recibe Claude
  son solo tus propias palabras tal como las oyó el micrófono. Un traspaso con palabras que no
  dijiste, o uno hecho mientras estás silenciado, se rechaza, y a la voz se le dice que no se pasó
  nada. Las frases de la voz acompañan a la petición como contexto citado, que a Claude se le indica
  usar solo para resolver nombres y ambigüedades, y la voz decide cuándo hacer el traspaso
  ([SECURITY.md](../../SECURITY.md#what-the-microphone-can-do)).
- **Aléjate mientras Claude trabaja.** La respuesta de Claude a tu petición vuelve a abrir la línea
  cerrada y la voz la dice. Si la voz se queda callada, la respuesta suena con un timbre y espera,
  así que no se pierde ([qué puede salir mal](#limitaciones-conocidas)).
- **Las preguntas de Claude, habladas.** Cuando Claude se detiene para preguntarte algo con
  opciones, la voz recibe la pregunta para planteártela: te explica las opciones con sus propias
  palabras todo el tiempo que quieras, y tu elección vuelve como respuesta. Puede que no saque la
  pregunta por sí sola ([limitaciones conocidas](#limitaciones-conocidas)).
- **Una voz para todas tus sesiones.** Une varias sesiones y elige en el menú con cuál hablar; el
  resultado de otra sesión que llega con la línea cerrada suena con un timbre y espera hasta que
  vuelvas a hablar.
- **Tu idioma.** A la voz se le indica responder en el idioma que hablas
  ([un límite](#limitaciones-conocidas)).

[Cómo se compara LiveBridge](#cómo-se-compara-livebridge) con el propio `/voice` de Claude Code y
otras formas de hablar con Claude.

<p align="center"><img src="../assets/readme-demo.gif" alt="Hablando con una sesión de Claude Code a través de LiveBridge" width="100%"></p>

<p align="center">El GIF no tiene sonido: <a href="https://getlivebridge.com/assets/livebridge-demo.mp4">mira la demo de 64 segundos con sonido</a> en getlivebridge.com o <a href="https://youtu.be/NDLqzBbbuI0">en YouTube</a>.</p>

**Local por diseño.** Sin telemetría y sin servidor propio: LiveBridge es un puente en tu Mac entre
tu propio codex y tu propio Claude Code. El mod habla con la aplicación por un socket Unix en una
carpeta que solo tu usuario puede abrir, que la aplicación comprueba en cada arranque y, si no es
así, se niega a servir desde ella, y la aplicación no escucha en ningún puerto de red. Tu voz, lo
que escribes en una sesión unida, y las respuestas y los resúmenes de Claude van a OpenAI a través
de tu codex, solo mientras hay una línea abierta; el trabajo de Claude va a Anthropic a través de tu
Claude Code. El único tráfico propio de la aplicación es una lectura del uso a través de tu codex
cuando abres el menú, y las [actualizaciones](guide.es.md#actualización) desde GitHub, cuya consulta
automática puedes desactivar. [Privacidad](privacy.es.md) enumera exactamente qué llega a OpenAI y
cada petición a GitHub; [SECURITY.md](../../SECURITY.md) explica de qué protege y de qué no protege.

**Sin paquetes de terceros.** La aplicación usa solo los frameworks de Apple, sin paquetes de Swift,
y el mod no incluye dependencias de npm. Una actualización solo se instala después de que se
verifique la atestación de compilación de GitHub para esa versión y de que la aplicación que
contiene supere sus comprobaciones de paquete, versión y firma
([qué comprueba una actualización](../../SECURITY.md#what-an-update-installs)).

Gratuito y de código abierto bajo la [licencia MIT](../../LICENSE). La voz funciona con tu plan de
ChatGPT, así que no hay clave de API ni factura aparte: sus minutos se descuentan del uso de Codex
de tu plan ([Facturación](#facturación-bajo-control-por-diseño)).

> **No oficial:** sin afiliación, respaldo ni soporte de Anthropic u OpenAI.
>
> **Construido sobre la API experimental de tiempo real de codex.** LiveBridge llega a la voz a
> través de codex con tu inicio de sesión de ChatGPT, una vía que OpenAI no documenta para
> aplicaciones de terceros, así que una versión de codex puede romperlo. Una vez por semana, CI
> comprueba la última versión de codex en npm frente a cada método, clave y valor de app-server que
> usa LiveBridge, y abre una incidencia que dice si lo supera. Un codex que responde con una forma
> que LiveBridge no entiende detiene la llamada con una frase que lo dice, y tus sesiones de Claude
> Code siguen funcionando sin la voz. Un cambio dentro de los mensajes de la voz durante una llamada
> no se detecta así: un traspaso que codex ya no marca como tal no llega a Claude, y el sonido corto
> de una petición en cola no suena.
>
> **Necesitas:** Apple Silicon con macOS 14 o posterior, Claude Code 2.1.301 o posterior y
> [codex](https://github.com/openai/codex) con sesión iniciada (`codex login`) en un plan de ChatGPT
> cuyo Codex incluya voz; los minutos de voz se descuentan de ese plan. Para compilar la aplicación
> tú mismo, también Xcode con Swift 6.0 o posterior. Los detalles están en [Requisitos](#requisitos).

## Inicio rápido

**Con un agente de programación:** pídele que siga
<https://raw.githubusercontent.com/getLiveBridge/LiveBridge/main/skills/livebridge-setup/SKILL.md>.
Comprueba tu Mac, ejecuta los comandos de abajo y te dice qué te toca hacer a ti
([Con un agente de programación](#con-un-agente-de-programación)). **A mano:**

```sh
# 1. The app, from LiveBridge's own Homebrew tap
brew install --cask getlivebridge/tap/livebridge

# 2. The mod, from this repository's marketplace
claude plugin marketplace add getLiveBridge/LiveBridge
claude plugin install livebridge@livebridge
```

3. Abre LiveBridge desde Aplicaciones. La primera vez, macOS pregunta si quieres abrir una
   aplicación descargada de internet; pulsa **Open**. LiveBridge vive en la barra de menús.
4. En la sesión de Claude Code con la que quieras hablar, escribe `/live`. Responde «Joined
   LiveBridge.» y sobre el prompt aparece una banda con **Voice off**, la sesión con la que habla la
   llamada y **Start**. En una sesión que ya estaba abierta antes del paso 2, ejecuta primero
   `/reload-plugins`.
5. Pulsa **Start**. La primera vez, macOS pide el micrófono: permítelo. En macOS 15 y posteriores
   también pregunta si LiveBridge puede encontrar dispositivos en tu red local; la línea de voz
   también lo necesita. La banda muestra ahora **Listening**: un detector de nivel de sonido en tu
   Mac espera, y ningún audio sale de tu Mac hasta que se abre la línea, por un sonido lo bastante
   fuerte (sea tu voz o una televisión) o por la respuesta, la pregunta o el aviso de permiso de
   Claude; mientras está abierta, el audio del micrófono va con ella. Con un mod actual, Start ya pide a la sesión un breve resumen cuando
   a la voz le falta parte de ella, como en una primera llamada, salvo que **Pause sync** lo
   retenga: Claude lo escribe a través de tu Claude Code, a cargo de tu uso de Claude, y llega a
   OpenAI solo con la línea ([cuándo](guide.es.md#la-banda-y-el-menú)).
6. Pregunta «¿En qué está trabajando esta sesión?». La banda muestra **Connecting** y luego
   **Live**, y la voz responde, desde la conversación de la sesión o pasando la pregunta a Claude.
   Pide un cambio y la voz se lo pasa a Claude y te dice el resultado cuando Claude termina. Cuando
   la conversación se calla, la línea se cierra y la banda vuelve a mostrar **Listening**
   ([cuándo](#facturación-bajo-control-por-diseño)).

¿Sin Homebrew? Cada [versión](https://github.com/getLiveBridge/LiveBridge/releases/latest) incluye
la aplicación como imagen de disco, compilada y atestada por GitHub Actions
([Desde la imagen de disco](#desde-la-imagen-de-disco)), o compílala tú mismo
([Desde el código fuente](#desde-el-código-fuente)). El mod se instala igual en cualquier caso.
[Instalación](#instalación) cubre la imagen de disco, la compilación desde el código fuente y los
permisos; [Actualización](guide.es.md#actualización), [Desinstalación](guide.es.md#desinstalación)
y [Uso](#uso) cubren el resto.

## Requisitos

LiveBridge 1.0.0 se probó el 2026-12-11 con la versión 2.1.341 de Claude Code y codex 0.177.1.

- macOS 14 o posterior en Apple Silicon.
- Claude Code 2.1.301 o posterior. CI ejecuta la comprobación de tipos, la validación y las pruebas
  del mod exactamente en esa versión.
- [Codex CLI](https://github.com/openai/codex) (`codex`, probado con 0.177.1), instalado con
  Homebrew (`brew install --cask codex`) o npm (`npm install -g @openai/codex`), en el `PATH` que
  tu shell define en una ventana de Terminal, y con sesión iniciada mediante `codex login` en un
  plan de ChatGPT cuyo Codex incluya voz (Plus, Pro, Business, Enterprise o Education, según los
  [precios de Codex de OpenAI](https://learn.chatgpt.com/docs/pricing)). Un codex más reciente
  funciona con todas las funciones de codex que LiveBridge no usa desactivadas, incluidas las que
  añada; si una versión cambia el formato de `codex features list`, la llamada se detiene y el menú
  lo dice.
- Para compilar la aplicación: Xcode con una toolchain de Swift 6.0 o posterior. Las versiones
  probadas están en [CONTRIBUTING.md](../../CONTRIBUTING.md#toolchain). La aplicación compilada
  funciona en macOS 14 o posterior.

## Instalación

El mod viene del marketplace de este repositorio (los comandos de [Inicio rápido](#inicio-rápido)),
que apunta a la etiqueta de la última versión, así que el mod que instalas es el de esa versión. La
aplicación va en `/Applications` la instales como la instales: con Homebrew, desde la imagen de
disco o compilada desde el código fuente. La imagen de disco, que Homebrew también instala, está
firmada con el Developer ID de LiveBridge y notarizada por Apple; una compilación desde el código
fuente no es ninguna de las dos cosas.

### Con un agente de programación

La skill de instalación, [`livebridge-setup`](../../skills/livebridge-setup/SKILL.md), está en el
formato abierto [Agent Skills](https://agentskills.io), así que cualquier agente de programación que
admita Agent Skills y funcione en una shell de tu Mac puede seguirla, entre ellos Claude Code y
Codex. Pide a tu agente que siga
<https://raw.githubusercontent.com/getLiveBridge/LiveBridge/main/skills/livebridge-setup/SKILL.md>,
o añade la skill a tu agente y pídele que configure LiveBridge:

```sh
npx skills add getLiveBridge/LiveBridge --skill livebridge-setup
```

El agente comprueba el Mac y los requisitos, instala la aplicación, codex si falta y el mod con los
comandos de arriba, cada uno por separado para que la comprobación de permisos de tu agente se
aplique a cada uno, y te dice qué te toca hacer a ti: iniciar sesión en codex, responder a los
diálogos de macOS y escribir `/live`. La skill le indica al agente que nunca responda a una
solicitud de permiso, pase `--yes`, use `sudo` ni lea un token; son instrucciones a un modelo de
lenguaje, y lo que puede detener un comando es la propia comprobación de permisos de tu agente
([cada comando que ejecuta](../../skills/README.md)).

### Desde la imagen de disco

1. Descarga
   [LiveBridge.dmg](https://github.com/getLiveBridge/LiveBridge/releases/latest/download/LiveBridge.dmg)
   de la última versión.
2. Compruébala con la [GitHub CLI](https://cli.github.com), en la carpeta donde la guardaste:

   ```sh
   gh attestation verify LiveBridge.dmg --repo getLiveBridge/LiveBridge \
     --signer-workflow getLiveBridge/LiveBridge/.github/workflows/release.yml \
     --source-ref refs/tags/vX.Y.Z --deny-self-hosted-runners
   ```

   donde `vX.Y.Z` es la etiqueta de la versión, tal como la nombra su página. Solo se supera con
   una imagen que el [flujo de trabajo de publicación](../../.github/workflows/release.yml) de este
   repositorio haya compilado a partir de esa etiqueta, en un runner alojado por GitHub, y que no
   haya cambiado desde entonces. La firma Developer ID, que macOS comprueba por sí solo, dice quién
   firmó la imagen; esta comprobación dice a partir de qué se compiló. No prueba que nadie haya
   revisado el código.
3. Ábrela y arrastra LiveBridge a Aplicaciones.
4. En el primer arranque, macOS pregunta si abrir una aplicación descargada de internet; pulsa
   **Open**.

### Con Homebrew

```sh
brew install --cask getlivebridge/tap/livebridge
```

Instala la misma imagen de disco desde el [tap propio de LiveBridge](https://github.com/getLiveBridge/homebrew-tap),
que no es uno de los casks de Homebrew. Homebrew puede pedirte primero que confíes en el tap, y
macOS pregunta en el primer arranque como se indica arriba. Después la aplicación se actualiza sola,
como explica [Actualización](guide.es.md#actualización).

### Desde el código fuente

`scripts/build-app.sh --release` compila la aplicación, la instala en `/Applications` (tu cuenta
debe poder escribir ahí, como puede la de un administrador) y la abre. Ejecútalo de nuevo para
recompilar. La compilación se firma ad hoc, así que macOS vuelve a pedir el micrófono después de
cada recompilación. Para conservar el permiso, ejecuta una vez
`scripts/build-app.sh --make-signing-identity`: pregunta antes, crea un certificado de firma de
código autofirmado en tu llavero de inicio de sesión, y las compilaciones de release posteriores se
firman con él.

El marketplace fija el mod a la etiqueta de la última versión, así que una aplicación compilada
desde la rama principal funciona con el mod de esa versión. Para que coincidan, compila la
etiqueta de la versión (`git checkout vX.Y.Z`) o carga el mod de tu copia de trabajo con
`claude --plugin-dir plugin`.

Una compilación desde el código fuente busca actualizaciones por sí sola solo si lo activas en
Settings. Instalar una actualización la reemplaza por la imagen de la versión, que está firmada con
el Developer ID de LiveBridge, no con tu certificado autofirmado, así que macOS vuelve a pedir el
micrófono una vez; **Install** lo dice y pregunta antes.

### Permisos

El primer Start pide a macOS el micrófono. Si se denegó, la llamada se detiene con una frase y la
opción **Open Microphone Settings** del menú de la barra de menús abre Privacidad y seguridad >
Micrófono, donde permites LiveBridge. macOS vuelve a preguntar tras cada recompilación desde el
código fuente firmada ad hoc (véase más arriba). En macOS 15 y posteriores, macOS también pregunta
si LiveBridge puede encontrar dispositivos en tu red local. La línea de voz necesita también este
segundo permiso; sin él, la llamada se detiene con una frase que indica dónde permitirlo.

### Actualización y desinstalación

LiveBridge se actualiza a sí mismo y a su mod cuando pulsas **Install**, y nunca por su cuenta;
[Actualización](guide.es.md#actualización) explica qué comprueba antes y cómo actualizar a mano.
[Desinstalación](guide.es.md#desinstalación) cubre el elemento del menú **Uninstall LiveBridge…**,
Homebrew, un clon del repositorio y los pasos a mano.

## Cómo se compara LiveBridge

Hay varias formas de usar la voz con Claude. A fecha de 2026-12-25:

- **El `/voice` de Claude Code** es dictado: lo que dices se transcribe en directo en la entrada del
  prompt y llega a Claude como lo haría un prompt escrito. Funciona en la CLI de Claude Code en
  macOS, Linux y Windows y en la extensión de VS Code, con un inicio de sesión de claude.ai
  ([documentación de Claude Code](https://code.claude.com/docs/en/voice-dictation)).
- **El modo de voz de Claude**, una conversación hablada con Claude, está en el chat de las
  aplicaciones de Claude. Claude Code tiene su propia llamada de voz, en beta pública en los planes
  Pro, Max, Ultra y Team: donde veas el botón **Talk to Claude**, en la pestaña Code de la
  aplicación de escritorio o en una sesión en la nube en claude.ai/code o en la aplicación móvil,
  Claude responde en voz alta y pasa tus peticiones a la sesión
  ([documentación de Claude Code](https://code.claude.com/docs/en/desktop#talk-to-claude-in-a-voice-call),
  [ayuda de Anthropic](https://support.claude.com/en/articles/11101966-use-voice-mode)).
- **Las herramientas de voz de la comunidad** para Claude Code son de varios tipos: interfaces de
  dictado, lectura en voz alta de las respuestas de Claude, bucles de voz bidireccionales y puentes
  telefónicos.

Lo que hace LiveBridge, según lo que hace su código:

- La voz es GPT-Live, a través de codex con tu inicio de sesión de ChatGPT, y sus minutos se
  descuentan del uso de Codex de tu plan de ChatGPT; tu sesión de Claude Code hace el trabajo con su
  propio modelo, sus herramientas y su modo de permisos.
- Funciona con cualquier sesión de Claude Code que cargue el mod, en un terminal o en la pestaña Code
  de la aplicación de escritorio, y una sola voz atiende a cada sesión que unes con `/live`.
- La línea se cierra cuando la conversación se calla, y la respuesta de Claude a una petición que la
  voz le pasó vuelve a abrirla.
- La petición que recibe Claude son solo tus propias palabras tal como las oyó el micrófono, con las
  frases de la voz como contexto citado; la aplicación rechaza cualquier otro traspaso
  ([detalles](known-limitations.es.md)).
- Nunca responde a una solicitud de permiso; lo haces tú, en Claude Code.

Para hablar con Claude solo con las aplicaciones y el plan de Anthropic, sin nada más que instalar,
las opciones de voz integradas de Claude son lo más sencillo.

## Preguntas frecuentes

### ¿Funciona LiveBridge en la aplicación de escritorio de Claude?

Sí, en la pestaña Code: una sesión de Claude Code ahí carga el mod, y `/live` la une a LiveBridge
como en un terminal. En una sesión cuyo proceso de Claude Code aún no ha arrancado, la aplicación
puede mostrar "/live isn't a command here."; el comando se ejecuta igualmente
([limitaciones conocidas](known-limitations.es.md)).

### ¿Necesita una clave de API de OpenAI, o cuesta algo más?

Sin clave de API y sin factura propia. LiveBridge es gratuito; la voz funciona a través de codex con
tu inicio de sesión de ChatGPT, así que sus minutos se descuentan del uso de Codex de tu plan de
ChatGPT, que requiere un plan cuyo Codex incluya voz. El trabajo de Claude se descuenta de tu uso de
Claude como siempre. La línea se cierra en silencio para ahorrar minutos
([Facturación](#facturación-bajo-control-por-diseño)).

### ¿Funciona en Windows, Linux o un Mac con Intel?

No. LiveBridge funciona en macOS 14 o posterior en Apple Silicon; hoy tanto la aplicación como el
mod están ligados a macOS ([Hoja de ruta](#hoja-de-ruta-y-ayuda-buscada)).

### ¿Es LiveBridge un producto oficial de Anthropic u OpenAI?

No. Es un proyecto independiente de código abierto, sin afiliación, respaldo ni soporte de
Anthropic u OpenAI. Ejecuta tu propio Claude Code y tu propio codex, con sesión iniciada en tus
propias cuentas.

### ¿Responde a las solicitudes de permiso de Claude Code?

No. LiveBridge no tiene código que responda a una solicitud de permiso: Claude ejecuta cada petición
de voz con el propio modo de permisos de la sesión, y una solicitud espera en Claude Code hasta que
la respondes en el teclado. A la voz se le avisa cuando una solicitud espera, y puede que no lo diga
([SECURITY.md](../../SECURITY.md#the-one-control-against-unwanted-actions)).

### ¿Puede la voz hacer que Claude haga algo que no dije?

La petición no puede contener palabras que no dijiste: Claude recibe como petición solo tus propias
palabras tal como las oyó el micrófono, y la aplicación rechaza cualquier otro traspaso. Las frases
de la voz llegan a Claude como contexto citado, que a Claude se le indica tratar como datos, una
instrucción y no un control: un «sí» que dices al «Borro las ramas antiguas, ¿sí?» de la voz es una
petición cuyo significado está en la frase de la voz. La voz también decide cuándo hacer el
traspaso, y todo lo que oye tu micrófono cuenta como habla
([SECURITY.md](../../SECURITY.md#what-the-microphone-can-do)).

### ¿Se envía el audio de mi micrófono todo el tiempo?

No. Mientras la línea está cerrada, funciona en tu Mac un detector de nivel de sonido y no se envía
nada. La línea se abre con cualquier sonido por encima de su umbral, sea tu voz o una televisión, y
envía audio desde 2 segundos antes de ese sonido; también se abre con la respuesta de Claude a una
petición que pasaste, una pregunta o un aviso de permiso, y envía audio desde ese momento. En ambos
casos envía lo que oye el micrófono hasta que se cierra, estés o no delante. Con Mute, LiveBridge no
tiene ningún micrófono ([Privacidad](privacy.es.md)).

### ¿Puede un agente de programación instalarlo por mí?

Sí, desde una shell de tu Mac: pídele que siga la skill de instalación
([Con un agente de programación](#con-un-agente-de-programación)). Tú sigues iniciando sesión en
codex, respondiendo a los diálogos de macOS y escribiendo `/live`.

### ¿Qué pasa cuando una nueva versión de codex o de Claude Code cambia algo?

Una vez por semana, CI comprueba la última versión de codex en npm frente a cada método, clave y
valor de app-server que usa LiveBridge, y abre una incidencia para ella; lo que llevan dentro los
mensajes de codex, y el audio, solo lo muestra una llamada real. CI también prueba el mod en la
versión más antigua de Claude Code que admite LiveBridge ([Requisitos](#requisitos)). Un codex que
responde con una forma que LiveBridge no entiende detiene la llamada con una frase que lo dice, y
Claude Code sigue funcionando; un cambio dentro de los mensajes de la voz puede, en cambio, dejar un
traspaso que nunca llega a Claude, y eso lo delata la ausencia del sonido de la petición.

## Limitaciones conocidas

[known-limitations.es.md](known-limitations.es.md) tiene la lista completa, con el registro detrás de
cada punto medido. En resumen:

- **La voz es un modelo de lenguaje y no siempre hace lo que se le dice.** A veces dice que está
  mirando sin pasar la petición, así que nada llega a Claude: si no sigue el sonido corto de una
  petición en cola, repítela. Puede decir en voz alta cosas como si las hubieras dicho tú; la
  petición que recibe Claude sigue siendo solo tus propias palabras. Puede quedarse callada cuando la
  respuesta de Claude reabre la línea; entonces la respuesta suena con un timbre y espera. Puede no
  mencionar una pregunta o una solicitud de permiso que Claude espera, así que no confíes en que te
  la anuncie cuando estés lejos del Mac. La solicitud sigue esperando en Claude Code, y LiveBridge
  nunca la responde.
- **Al llegar al límite de uso de tu plan de ChatGPT** la voz se detiene hasta que el límite se
  reinicia. Claude Code sigue trabajando, y sus respuestas esperan.
- **Donde una organización gestiona Claude Code**, nada en LiveBridge te avisa de que espera una
  solicitud de permiso, y algunos ajustes gestionados impiden que el mod se cargue.
- **`/live`** necesita `/reload-plugins`, o reabrir la sesión, en una sesión que estaba abierta
  antes de instalar el mod.
- Si la voz ya dijo un resultado en espera se juzga por sus palabras, solo en inglés y ruso. La lista
  completa también trata **Connect over TCP**, los prompts que no se escribieron, los proveedores sin
  el modelo de resumen y las sesiones que siguen con un mod anterior.

## Uso

En la sesión de Claude Code con la que quieras hablar, `/live` la une a LiveBridge y `/live off` la
saca. **Start**, en la banda sobre el prompt o en el menú de la barra de menús, inicia la llamada;
**Mute** libera el micrófono mientras la llamada sigue, **Stop** termina la llamada y **Talk here** la
pasa a la sesión en cuya banda lo pulsas. El menú de la barra de menús lista las sesiones unidas, la
conversación del objetivo con la voz, tus minutos y tu uso, y **Settings…**: tu propio prompt para
la voz, cuánto tiempo mantiene el silencio la línea abierta y cómo llegan tus sesiones a la voz.

[guide.es.md](guide.es.md) describe cada comando, la banda, el menú y cada ajuste, y lo que hace la
voz con tus peticiones y con las respuestas y preguntas de Claude.

## Facturación bajo control por diseño

Una línea de voz en tiempo real cuesta mientras está abierta, así que LiveBridge la abre solo
mientras alguien habla, mientras aún puede llegar la respuesta de Claude a tu petición (hasta 2
minutos después de cada traspaso), o para decirte la respuesta de Claude, una pregunta que te hace
o que espera tu aprobación. Mientras la línea está cerrada, el micrófono solo alimenta un detector de
nivel de sonido en tu Mac y no se envía audio; cualquier sonido lo bastante fuerte abre la línea. El
menú muestra los minutos que la línea estuvo abierta y cuánto llevas usado de Codex y de Claude; la
página de uso de tu plan es la referencia.
[guide.es.md](guide.es.md#facturación-bajo-control-por-diseño) tiene cada regla.

## Privacidad

En resumen: sin telemetría, sin servidor propio y sin puerto de red, y tu voz, lo que escribes en una
sesión unida y las respuestas y resúmenes de Claude llegan a OpenAI a través de tu codex solo
mientras una línea está abierta. [privacy.es.md](privacy.es.md) enumera cada elemento que llega a
OpenAI y sus límites, qué cubre el filtro de credenciales, cada petición a GitHub y lo que la
aplicación guarda en tu Mac.

[SECURITY.md](../../SECURITY.md) contiene el modelo de amenazas: en resumen, todo lo que tu micrófono
pueda oír puede convertirse en una petición que Claude ejecuta con el propio modo de permisos de la
sesión.

## Cómo funciona

[docs/architecture/overview.md](../../docs/architecture/overview.md) describe los componentes, el
protocolo entre el mod y la aplicación, y los flujos de mensajes;
[ADR 0001](../../docs/adr/0001-platform-findings.md) recoge los hechos de la plataforma en los que se
basa el diseño.

## Hoja de ruta y ayuda buscada

Hoy LiveBridge es una aplicación de Mac, un agente de trabajo (Claude Code) y un proveedor de voz
(codex con un inicio de sesión de ChatGPT). Los tres se unen en interfaces estrechas, y cada
dirección siguiente está abierta a colaboradores. Las incidencias correspondientes llevan la
etiqueta
[help wanted](https://github.com/getLiveBridge/LiveBridge/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22);
[CONTRIBUTING.md](../../CONTRIBUTING.md#where-to-start) indica los archivos que conviene leer primero.

- **Windows y Linux.** La aplicación de la barra de menús, su página de audio y el servidor de
  sockets están ligados a macOS. El protocolo entre el mod y la aplicación es portable; el mod
  encuentra la aplicación por una ruta de socket de macOS y la abre con el `open` de macOS, así que
  un port necesita una aplicación para la nueva plataforma que hable el mismo protocolo, y un cambio
  en cómo el mod la encuentra y la abre.
- **Otros agentes como agente de trabajo**, como Codex CLI, Hermes Agent o Gemini CLI: cada uno
  necesita su propio adaptador que hable el mismo protocolo que el mod de Claude Code.
- **Otros proveedores de voz**, como la OpenAI Realtime API con tu propia clave de API o la Gemini
  Live API de Google: cada uno sería otra implementación del protocolo en tiempo real de la
  aplicación.

## Contribuir

Las contribuciones son bienvenidas. Para cualquier cosa mayor que una corrección, abre antes una
incidencia para acordar el planteamiento antes de empezar el trabajo. Buenos lugares para empezar
son las incidencias
[help wanted](https://github.com/getLiveBridge/LiveBridge/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22),
las [limitaciones conocidas](#limitaciones-conocidas) y las direcciones de la
[hoja de ruta](#hoja-de-ruta-y-ayuda-buscada) anterior.

Puedes usar asistentes de programación: indica en la pull request qué partes generó una
herramienta, ejecuta `scripts/check.sh` y prepárate para explicar cada línea cambiada
([contribuciones asistidas por IA](../../CONTRIBUTING.md#ai-assisted-contributions)).

- [CONTRIBUTING.md](../../CONTRIBUTING.md): la estructura, la toolchain, las comprobaciones
  (`scripts/check.sh`) y las convenciones.
- [Formularios de incidencias](https://github.com/getLiveBridge/LiveBridge/issues/new/choose): informa de un error o pide una función.
- [CODE_OF_CONDUCT.md](../../CODE_OF_CONDUCT.md): cómo nos tratamos aquí.
- [SECURITY.md](../../SECURITY.md): informa de una vulnerabilidad en privado, no en una incidencia
  pública.
- [CHANGELOG.md](../../CHANGELOG.md): qué cambió en cada versión.

## Créditos

El protocolo entre el mod y la aplicación se inspiró en
[claude-code-voice-mod](https://github.com/ldk00315-jpg/claude-code-voice-mod). No se copió código
ni texto de él.

## Licencia

[MIT](../../LICENSE).
