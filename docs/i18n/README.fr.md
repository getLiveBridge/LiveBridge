<p align="center"><a href="../../README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.es.md">Español</a> · <b>Français</b> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a></p>

<p align="center"><img src="../../site/assets/icon.png" alt="Icône de l'application LiveBridge" width="144"></p>

<h1 align="center">LiveBridge</h1>

<p align="center"><strong>LiveBridge est une application de barre des menus macOS, gratuite et open source, pour parler à Claude Code à voix haute : GPT-Live tient la conversation sur votre offre ChatGPT, et votre session Claude Code ouverte fait le travail.</strong></p>

<p align="center">Pour qui utilise Claude Code sur un Mac Apple Silicon, avec une offre ChatGPT dont le Codex inclut la voix.</p>

<p align="center">
  <a href="https://github.com/getLiveBridge/LiveBridge/actions/workflows/ci.yml"><img src="https://github.com/getLiveBridge/LiveBridge/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/getLiveBridge/LiveBridge"><img src="https://api.scorecard.dev/projects/github.com/getLiveBridge/LiveBridge/badge" alt="OpenSSF Scorecard"></a>
  <a href="https://www.bestpractices.dev/projects/16502"><img src="https://www.bestpractices.dev/projects/16502/badge" alt="OpenSSF Best Practices"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B%20%C2%B7%20Apple%20Silicon-lightgrey.svg" alt="Plateforme : macOS 14+ sur Apple Silicon">
</p>

<p align="center">
  <a href="https://getlivebridge.com">getlivebridge.com</a> ·
  <a href="#démarrage-rapide">Démarrage rapide</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#comparaison">Comparaison</a> ·
  <a href="#faq">FAQ</a> ·
  <a href="#utilisation">Utilisation</a> ·
  <a href="#facturation-maîtrisée-par-conception">Facturation</a> ·
  <a href="#confidentialité">Confidentialité</a> ·
  <a href="#limitations-connues">Limitations</a> ·
  <a href="#contribuer">Contribuer</a>
</p>

*Le texte anglais fait foi ([README.md](../../README.md)) ; cette traduction peut avoir du retard.*

L'application garde une ligne vocale GPT-Live prête à l'emploi via la Codex CLI d'OpenAI
(`codex app-server`), avec votre connexion ChatGPT, sans clé d'API. La voix fait office
d'accueil : elle discute, demande ce que vous voulez dire, et confie le vrai travail à votre session
Claude Code par l'intermédiaire d'un petit mod Claude Code, `livebridge`. Claude fait le travail
avec son propre modèle, ses propres outils et son propre mode de permissions, et la voix vous
annonce le résultat. La voix suit aussi ce que vous tapez dans la session et ce que Claude répond,
vous pouvez donc passer de la parole au clavier.

**Une conversation, pas une dictée.** GPT-Live écoute pendant qu'il parle : coupez-le et il
s'arrête pour vous écouter ; réfléchissez à voix haute et il peut glisser un petit « mm-hmm ».
**La ligne se ferme quand la conversation se tait :** OpenAI facture la voix à la minute, donc
après un silence dont vous fixez la durée dans [Settings](guide.fr.md#réglages) (20 secondes par
défaut), la ligne se ferme, et elle se rouvre quand vous parlez, la conversation reprenant là où
vous l'aviez laissée. Le silence avant la fermeture est facturé, tout comme l'attente, jusqu'à
2 minutes, de la réponse de Claude après une transmission ; **Mute** ne ferme pas la ligne et
n'économise donc aucune minute ([Facturation](#facturation-maîtrisée-par-conception)).

- **Les tours de Claude vont au travail.** Demandez « qu'est-ce que tu voulais dire ? » ou « quel
  est le risque avec B ? » et la voix a pour consigne d'y répondre à partir de la conversation
  qu'elle partage avec la session, si bien que la question ne lance pas de tour de Claude. Une fois
  que vous avez décidé, elle transmet la demande à Claude ; une question qui a besoin du code va
  toujours à Claude. Quand il manque à la voix une partie de la session, la ligne demande à côté un
  bref résumé, écrit par le modèle choisi dans Settings (Haiku 5.5 par défaut) (tant que
  **Pause sync** est actif, seulement quand elle n'a aucun résumé).
- **La demande, ce sont vos propres mots.** Quoi que dise la voix, la demande que reçoit Claude
  n'est faite que de vos propres mots tels que le microphone les a entendus. Une transmission dont
  vous n'avez pas dit les mots, ou faite pendant que Mute est actif, est refusée, et la voix apprend
  que rien n'a été transmis. Les phrases de la voix accompagnent la demande comme contexte cité,
  que Claude a pour consigne d'utiliser seulement pour lever les ambiguïtés et identifier les noms,
  et c'est la voix qui décide quand transmettre
  ([SECURITY.md](../../SECURITY.md#what-the-microphone-can-do)).
- **Éloignez-vous pendant que Claude travaille.** La réponse de Claude à votre demande rouvre la
  ligne fermée et la voix la dit. Si la voix reste muette, la réponse sonne un carillon et attend,
  elle n'est donc pas perdue ([ce qui peut mal tourner](#limitations-connues)).
- **Les questions de Claude, discutées de vive voix.** Quand Claude s'arrête pour vous poser une
  question à options, la voix reçoit la question pour vous la poser : elle explique les options
  avec ses propres mots aussi longtemps que vous le voulez, et votre choix repart comme réponse.
  Elle peut ne pas aborder la question d'elle-même ([limitations connues](#limitations-connues)).
- **Une seule voix pour toutes vos sessions.** Reliez plusieurs sessions et choisissez dans le menu
  celle à qui parler ; le résultat d'une autre session qui arrive pendant que la ligne est fermée
  sonne un carillon et attend la prochaine fois que vous parlez.
- **Votre langue.** La voix a pour consigne de répondre dans la langue que vous parlez
  ([une limite](#limitations-connues)).

[Comparaison](#comparaison) de LiveBridge avec le `/voice` de Claude Code et d'autres façons de
parler à Claude.

<p align="center"><img src="../assets/readme-demo.gif" alt="Conversation avec une session Claude Code via LiveBridge" width="100%"></p>

<p align="center">Le GIF est muet : <a href="https://getlivebridge.com/assets/livebridge-demo.mp4">regardez la démo de 64 secondes avec le son</a> sur getlivebridge.com ou <a href="https://youtu.be/NDLqzBbbuI0">sur YouTube</a>.</p>

**Local par conception.** Pas de télémétrie et pas de serveur propre : LiveBridge est un pont sur
votre Mac entre votre propre codex et votre propre Claude Code. Le mod parle à l'application par un
socket Unix situé dans un dossier que seul votre utilisateur peut ouvrir, ce que l'application
vérifie à chaque démarrage, faute de quoi elle refuse de servir, et l'application n'écoute sur
aucun port réseau. Votre voix, ce que vous tapez dans une session reliée, et les réponses et
résumés de Claude vont à OpenAI via votre codex, uniquement tant qu'une ligne est ouverte ; le
travail de Claude va à Anthropic via votre Claude Code. Le seul trafic propre à l'application est
une lecture de l'utilisation via votre codex quand vous ouvrez le menu, et les [mises à
jour](guide.fr.md#mises-à-jour) depuis GitHub, dont vous pouvez désactiver la vérification
automatique. [Confidentialité](privacy.fr.md) liste précisément ce qui parvient à OpenAI et chaque
requête vers GitHub ; [SECURITY.md](../../SECURITY.md) explique ce que cela protège et ne protège
pas.

**Aucun paquet tiers.** L'application n'utilise que les frameworks d'Apple, sans paquet Swift, et
le mod n'embarque aucune dépendance npm. Une mise à jour ne s'installe qu'après vérification de
l'attestation de build de GitHub pour cette version, et si l'application qu'elle contient passe
ses vérifications de bundle, de version et de signature
([ce que vérifie une mise à jour](../../SECURITY.md#what-an-update-installs)).

Gratuit et open source sous [licence MIT](../../LICENSE). La voix fonctionne sur votre offre
ChatGPT, donc pas de clé d'API ni de facture séparée : ses minutes sont décomptées de l'usage Codex
de votre offre ([Facturation](#facturation-maîtrisée-par-conception)).

> **Non officiel :** ni affilié à Anthropic ou OpenAI, ni approuvé ni soutenu par eux.
>
> **Construit sur l'API temps réel expérimentale de codex.** LiveBridge atteint la voix via codex
> avec votre connexion ChatGPT, une voie qu'OpenAI ne documente pas pour les applications tierces,
> donc une version de codex peut la casser. Une fois par semaine, la CI vérifie la dernière version
> de codex sur npm pour chaque méthode, clé et valeur d'app-server qu'utilise LiveBridge, et ouvre
> un ticket qui dit si elle passe. Un codex qui répond sous une forme que LiveBridge ne comprend pas
> arrête l'appel avec une phrase qui le dit, et vos sessions Claude Code continuent de fonctionner
> sans la voix. Un changement à l'intérieur des messages de la voix pendant un appel n'est pas
> détecté ainsi : une transmission que codex ne marque plus comme telle n'atteint pas Claude, et le
> petit son d'une demande mise en file ne retentit pas.
>
> **Il vous faut :** Apple Silicon avec macOS 14 ou ultérieur, Claude Code 2.1.301 ou ultérieur, et
> [codex](https://github.com/openai/codex) connecté (`codex login`) à une offre ChatGPT dont le Codex
> inclut la voix ; les minutes de voix sont décomptées de cette offre. Pour compiler l'application
> vous-même, il faut aussi Xcode avec Swift 6.0 ou ultérieur. Le détail se trouve sous
> [Prérequis](#prérequis).

## Démarrage rapide

**Avec un agent de code :** demandez-lui de suivre
<https://raw.githubusercontent.com/getLiveBridge/LiveBridge/main/skills/livebridge-setup/SKILL.md>.
Il vérifie votre Mac, exécute les commandes ci-dessous et vous dit ce qui reste à faire de votre
côté ([Avec un agent de code](#avec-un-agent-de-code)). **À la main :**

```sh
# 1. The app, from LiveBridge's own Homebrew tap
brew install --cask getlivebridge/tap/livebridge

# 2. The mod, from this repository's marketplace
claude plugin marketplace add getLiveBridge/LiveBridge
claude plugin install livebridge@livebridge
```

3. Ouvrez LiveBridge depuis Applications. La première fois, macOS demande s'il faut ouvrir une
   application téléchargée depuis internet ; cliquez sur **Open**. LiveBridge vit dans la barre des
   menus.
4. Dans la session Claude Code à laquelle vous voulez parler, tapez `/live`. Elle répond « Joined
   LiveBridge. », et une bande apparaît au-dessus du prompt avec **Voice off**, la session à laquelle
   parle l'appel, et **Start**. Dans une session déjà ouverte avant l'étape 2, lancez d'abord
   `/reload-plugins`.
5. Appuyez sur **Start**. La première fois, macOS demande l'accès au microphone : autorisez-le. Sur
   macOS 15 et ultérieur, il demande aussi si LiveBridge peut trouver des appareils sur votre
   réseau local ; la ligne vocale en a besoin aussi. La bande affiche alors **Listening** : un
   détecteur de niveau sonore sur votre Mac attend, et aucun son ne quitte votre Mac tant que la
   ligne ne s'ouvre pas, pour un son assez fort (votre voix comme une télévision) ou pour la
   réponse, la question ou l'avis de permission de Claude ; tant qu'elle est ouverte, l'audio du
   microphone part avec elle. Avec un mod à jour,
   Start demande déjà à la session un bref résumé quand il manque à la voix une partie de la
   session, comme lors d'un premier appel, sauf si **Pause sync** le retient : Claude l'écrit via
   votre Claude Code, sur votre usage de Claude, et il ne part chez OpenAI qu'avec la ligne
   ([quand](guide.fr.md#la-bande-et-le-menu)).
6. Demandez « Sur quoi travaille cette session ? ». La bande affiche **Connecting**, puis **Live**,
   et la voix répond, à partir de la conversation de la session ou en transmettant la question à
   Claude. Demandez une modification : la voix la transmet à Claude et vous dit le résultat quand
   Claude a fini. Quand la conversation se tait, la ligne se ferme et la bande affiche de nouveau
   **Listening** ([quand](#facturation-maîtrisée-par-conception)).

Pas de Homebrew ? Chaque [version](https://github.com/getLiveBridge/LiveBridge/releases/latest)
fournit l'application sous forme d'image disque, compilée et attestée par GitHub Actions
([Depuis l'image disque](#depuis-limage-disque)), ou compilez-la vous-même
([Depuis les sources](#depuis-les-sources)). Le mod s'installe de la même manière dans tous les cas.
[Installation](#installation) couvre l'image disque, la compilation depuis les sources et les
autorisations ; [Mises à jour](guide.fr.md#mises-à-jour),
[Désinstallation](guide.fr.md#désinstallation) et [Utilisation](#utilisation) couvrent le reste.

## Prérequis

LiveBridge 1.0.0 a été testé le 2026-12-11 avec Claude Code en version 2.1.341 et codex 0.177.1.

- macOS 14 ou ultérieur sur Apple Silicon.
- Claude Code 2.1.301 ou ultérieur. La CI exécute la vérification de types, la validation et les
  tests du mod sur exactement cette version.
- [Codex CLI](https://github.com/openai/codex) (`codex`, testé avec 0.177.1), installé avec
  Homebrew (`brew install --cask codex`) ou npm (`npm install -g @openai/codex`), présent dans le
  `PATH` que votre shell définit dans une fenêtre Terminal, et connecté avec `codex login` à une
  offre ChatGPT dont le Codex inclut la voix (Plus, Pro, Business, Enterprise ou Education, selon
  les [tarifs de Codex d'OpenAI](https://learn.chatgpt.com/docs/pricing)). Un codex plus récent
  tourne avec désactivée chaque fonctionnalité de codex que LiveBridge n'utilise pas, y compris
  celles qu'il ajoute ; si une version change le format de `codex features list`, l'appel s'arrête
  et le menu le dit.
- Pour compiler l'application : Xcode avec une chaîne d'outils Swift 6.0 ou ultérieure. Les
  versions testées sont indiquées dans [CONTRIBUTING.md](../../CONTRIBUTING.md#toolchain).
  L'application compilée fonctionne sur macOS 14 ou ultérieur.

## Installation

Le mod provient de la marketplace de ce dépôt (les commandes du [Démarrage
rapide](#démarrage-rapide)), qui désigne le tag de la dernière version : le mod que vous installez
est donc celui de cette version. L'application va dans `/Applications` quelle que soit la façon de
l'installer : avec Homebrew, depuis l'image disque, ou compilée depuis les sources. L'image disque,
que Homebrew installe aussi, est signée avec le Developer ID de LiveBridge et notarisée par Apple ;
une compilation depuis les sources n'est ni l'un ni l'autre.

### Avec un agent de code

Le skill d'installation, [`livebridge-setup`](../../skills/livebridge-setup/SKILL.md), est au
format ouvert [Agent Skills](https://agentskills.io) : tout agent de code qui prend en charge les
Agent Skills et tourne dans un shell sur votre Mac peut le suivre, Claude Code et Codex compris.
Demandez à votre agent de suivre
<https://raw.githubusercontent.com/getLiveBridge/LiveBridge/main/skills/livebridge-setup/SKILL.md>,
ou ajoutez le skill à votre agent et demandez-lui d'installer LiveBridge :

```sh
npx skills add getLiveBridge/LiveBridge --skill livebridge-setup
```

L'agent vérifie le Mac et les prérequis, installe l'application, codex s'il manque et le mod avec
les commandes ci-dessus, chacune séparément pour que la vérification des permissions de votre agent
s'applique à chacune, et vous dit ce qui reste à faire de votre côté : vous connecter à codex,
répondre aux dialogues de macOS et taper `/live`. Le skill dit à l'agent de ne jamais répondre à
une demande de permission, passer `--yes`, utiliser `sudo` ni lire un jeton ; ce sont des
instructions à un modèle de langage, et ce qui peut arrêter une commande est la propre vérification
des permissions de votre agent ([chaque commande qu'il exécute](../../skills/README.md)).

### Depuis l'image disque

1. Téléchargez
   [LiveBridge.dmg](https://github.com/getLiveBridge/LiveBridge/releases/latest/download/LiveBridge.dmg)
   depuis la dernière version.
2. Vérifiez-la avec la [GitHub CLI](https://cli.github.com), dans le dossier où vous l'avez
   enregistrée :

   ```sh
   gh attestation verify LiveBridge.dmg --repo getLiveBridge/LiveBridge \
     --signer-workflow getLiveBridge/LiveBridge/.github/workflows/release.yml \
     --source-ref refs/tags/vX.Y.Z --deny-self-hosted-runners
   ```

   où `vX.Y.Z` est le tag de la version, tel que sa page le nomme. La vérification ne réussit que
   pour une image que le [workflow de publication](../../.github/workflows/release.yml) de ce dépôt a
   compilée à partir de ce tag, sur un runner hébergé par GitHub, et qui n'a pas changé depuis.
   La signature Developer ID, que macOS vérifie de lui-même, dit qui a signé l'image ; cette
   vérification dit à partir de quoi elle a été compilée. Elle ne prouve pas que quiconque ait
   relu le code.
3. Ouvrez-la et faites glisser LiveBridge dans Applications.
4. Au premier lancement, macOS demande s'il faut ouvrir une application téléchargée sur Internet ;
   cliquez sur **Open**.

### Avec Homebrew

```sh
brew install --cask getlivebridge/tap/livebridge
```

Cette commande installe la même image disque depuis le [tap de LiveBridge](https://github.com/getLiveBridge/homebrew-tap), qui n'est pas un
cask officiel de Homebrew. Homebrew peut d'abord vous demander de faire confiance à ce tap, et macOS
demande confirmation au premier lancement comme indiqué plus haut. L'application se met ensuite à
jour seule, comme l'explique [Mises à jour](guide.fr.md#mises-à-jour).

### Depuis les sources

`scripts/build-app.sh --release` compile l'application, l'installe dans `/Applications` (votre
compte doit pouvoir y écrire, comme celui d'un administrateur) et l'ouvre. Relancez-le pour
recompiler. La compilation est signée ad hoc, donc macOS redemande l'accès au microphone après
chaque recompilation. Pour conserver l'autorisation, exécutez une fois
`scripts/build-app.sh --make-signing-identity` : il demande d'abord confirmation, puis crée dans
votre trousseau de session un certificat de signature de code auto-signé, et les compilations
release suivantes sont signées avec lui.

La marketplace épingle le mod au tag de la dernière version : une application compilée depuis la
branche principale tourne donc avec le mod de cette version. Pour les faire correspondre,
compilez le tag de la version (`git checkout vX.Y.Z`) ou chargez le mod de votre copie de travail
avec `claude --plugin-dir plugin`.

Une compilation depuis les sources ne vérifie les mises à jour d'elle-même que si vous l'activez
dans Settings. Installer une mise à jour la remplace par l'image de la version, signée avec le
Developer ID de LiveBridge et non avec votre certificat auto-signé, si bien que macOS redemande
l'accès au microphone une fois ; **Install** le signale et demande d'abord confirmation.

### Autorisations

Le premier Start demande à macOS l'accès au microphone. S'il a été refusé, l'appel s'arrête avec
une phrase d'explication, et **Open Microphone Settings** dans le menu de la barre des menus
ouvre Confidentialité et sécurité > Microphone, où vous autorisez LiveBridge. macOS redemande
après chaque recompilation depuis les sources signée ad hoc (voir ci-dessus). Sur macOS 15 et
ultérieur, macOS demande aussi si LiveBridge peut trouver des appareils sur votre réseau local.
La ligne vocale a besoin de cette seconde autorisation également ; sans elle, l'appel s'arrête
avec une phrase qui indique où l'accorder.

### Mises à jour et désinstallation

LiveBridge se met à jour, lui et son mod, quand vous cliquez sur **Install**, et jamais de lui-même ;
[Mises à jour](guide.fr.md#mises-à-jour) dit ce qu'il vérifie d'abord et comment mettre à jour à la
main. [Désinstallation](guide.fr.md#désinstallation) couvre l'élément de menu
**Uninstall LiveBridge…**, Homebrew, un clone du dépôt et les étapes à la main.

## Comparaison

Il existe plusieurs façons d'utiliser votre voix avec Claude. Au 2026-12-25 :

- **Le `/voice` de Claude Code** est une dictée : votre parole est transcrite en direct dans la
  zone de saisie du prompt, et part à Claude comme le ferait un prompt tapé. Il fonctionne dans la
  CLI Claude Code sur macOS, Linux et Windows et dans l'extension VS Code, avec une connexion
  claude.ai ([documentation de Claude Code](https://code.claude.com/docs/en/voice-dictation)).
- **Le mode vocal de Claude**, une conversation parlée avec Claude, se trouve dans le chat des
  applications Claude. Claude Code a son propre appel vocal, en bêta publique avec les forfaits Pro,
  Max, Ultra et Team : là où vous voyez le bouton **Talk to Claude**, dans l'onglet Code de
  l'application de bureau ou dans une session cloud sur claude.ai/code ou dans l'application mobile,
  Claude répond à voix haute et transmet vos demandes à la session
  ([documentation de Claude Code](https://code.claude.com/docs/en/desktop#talk-to-claude-in-a-voice-call),
  [aide Anthropic](https://support.claude.com/en/articles/11101966-use-voice-mode)).
- **Les outils vocaux communautaires** pour Claude Code sont de plusieurs sortes : interfaces de
  dictée, lecture à voix haute des réponses de Claude, boucles vocales bidirectionnelles et
  passerelles téléphoniques.

Ce que fait LiveBridge, d'après ce que fait son code :

- La voix est GPT-Live, via codex avec votre connexion ChatGPT, et ses minutes sont décomptées de
  l'usage Codex de votre offre ChatGPT ; votre session Claude Code fait le travail avec son propre
  modèle, ses propres outils et son propre mode de permissions.
- Il fonctionne avec toute session Claude Code qui charge le mod, dans un terminal ou dans l'onglet
  Code de l'application de bureau, et une seule voix sert chaque session que vous reliez avec
  `/live`.
- La ligne se ferme quand la conversation se tait, et la réponse de Claude à une demande que la
  voix a transmise la rouvre.
- La demande que reçoit Claude n'est faite que de vos propres mots tels que le microphone les a
  entendus, avec les phrases de la voix comme contexte cité ; l'application refuse toute autre
  transmission ([détails](known-limitations.fr.md)).
- Il ne répond jamais à une demande de permission ; c'est vous qui le faites, dans Claude Code.

Pour parler à Claude avec les seules applications et l'offre d'Anthropic, sans rien d'autre à
installer, les options vocales intégrées de Claude sont le choix le plus simple.

## FAQ

### LiveBridge fonctionne-t-il dans l'application de bureau Claude ?

Oui, dans l'onglet Code : une session Claude Code y charge le mod, et `/live` la relie à
LiveBridge comme dans un terminal. Dans une session dont le processus Claude Code n'a pas encore
démarré, l'application peut afficher « /live isn't a command here. » ; la commande s'exécute
quand même ([limitations connues](known-limitations.fr.md)).

### Faut-il une clé d'API OpenAI, ou cela coûte-t-il en plus ?

Pas de clé d'API, et pas de facture propre. LiveBridge est gratuit ; la voix passe par codex avec
votre connexion ChatGPT, donc ses minutes sont décomptées de l'usage Codex de votre offre ChatGPT,
ce qui demande une offre dont le Codex inclut la voix. Le travail de Claude est décompté de votre
usage de Claude comme d'habitude. La ligne se ferme dans le silence pour économiser des minutes
([Facturation](#facturation-maîtrisée-par-conception)).

### Fonctionne-t-il sous Windows, Linux ou sur un Mac Intel ?

Non. LiveBridge fonctionne sur macOS 14 ou ultérieur sur Apple Silicon ; l'application et le mod
sont tous deux liés à macOS aujourd'hui
([Feuille de route](#feuille-de-route-et-aide-recherchée)).

### LiveBridge est-il un produit officiel d'Anthropic ou d'OpenAI ?

Non. C'est un projet open source indépendant, ni affilié à Anthropic ou OpenAI, ni approuvé ni
soutenu par eux. Il fait tourner votre propre Claude Code et votre propre codex, connectés avec vos
propres comptes.

### Répond-il aux demandes de permission de Claude Code ?

Non. LiveBridge n'a aucun code qui réponde à une demande de permission : Claude exécute chaque
demande vocale sous le mode de permissions propre à la session, et une demande attend dans Claude
Code jusqu'à ce que vous y répondiez au clavier. La voix est informée quand une demande attend, et
peut ne pas le dire
([SECURITY.md](../../SECURITY.md#the-one-control-against-unwanted-actions)).

### La voix peut-elle faire faire à Claude quelque chose que je n'ai pas dit ?

La demande ne peut pas contenir de mots que vous n'avez pas dits : Claude ne reçoit comme demande
que vos propres mots tels que le microphone les a entendus, et l'application refuse toute autre
transmission. Les phrases de la voix parviennent à Claude comme contexte cité, que Claude a pour
consigne de traiter comme des données, une instruction et non un contrôle : un « oui » que vous
dites au « Je supprime les anciennes branches, oui ? » de la voix est une demande dont le sens se
trouve dans la phrase de la voix. C'est aussi la voix qui décide quand transmettre, et tout ce que
votre microphone entend compte comme de la parole
([SECURITY.md](../../SECURITY.md#what-the-microphone-can-do)).

### L'audio de mon microphone est-il envoyé en permanence ?

Non. Tant que la ligne est fermée, un détecteur de niveau sonore tourne sur votre Mac et rien
n'est envoyé. La ligne s'ouvre pour tout son au-dessus de son seuil, votre voix comme une
télévision, et envoie l'audio depuis 2 secondes avant ce son ; elle s'ouvre aussi pour la réponse
de Claude à une demande que vous avez transmise, une question ou un avis de permission, et envoie
l'audio à partir de ce moment. Dans les deux cas, elle envoie ce que le microphone entend jusqu'à
sa fermeture, que vous soyez là ou non. Tant que Mute est actif, LiveBridge ne détient aucun
microphone ([Confidentialité](privacy.fr.md)).

### Un agent de code peut-il l'installer pour moi ?

Oui, depuis un shell sur votre Mac : demandez-lui de suivre le skill d'installation
([Avec un agent de code](#avec-un-agent-de-code)). Vous vous connectez toujours vous-même à codex,
répondez aux dialogues de macOS et tapez `/live`.

### Que se passe-t-il quand une nouvelle version de codex ou de Claude Code change quelque chose ?

Une fois par semaine, la CI vérifie la dernière version de codex sur npm pour chaque méthode,
clé et valeur d'app-server qu'utilise LiveBridge, et ouvre un ticket pour elle ; ce que contiennent
les messages de codex, ainsi que l'audio, seul un vrai appel le montre. La CI teste aussi le mod sur
le plus ancien Claude Code que LiveBridge prend en charge ([Prérequis](#prérequis)). Un codex qui
répond sous une forme que LiveBridge ne comprend pas arrête l'appel avec une phrase qui le dit, et
Claude Code continue de travailler ; un changement à l'intérieur des messages de la voix peut en
revanche laisser une transmission qui n'atteint jamais Claude, ce que montre l'absence du son de
demande.

## Limitations connues

[known-limitations.fr.md](known-limitations.fr.md) donne la liste complète, avec l'enregistrement
derrière chaque point mesuré. En bref :

- **La voix est un modèle de langage, et elle ne fait pas toujours ce qu'on lui dit.** Elle dit
  parfois qu'elle regarde sans transmettre la demande, si bien que rien n'atteint Claude : si le
  petit son d'une demande mise en file ne suit pas, répétez-la. Elle peut dire à voix haute des
  choses comme si vous les aviez dites ; la demande que reçoit Claude reste faite uniquement de vos
  propres mots. Elle peut rester muette quand la réponse de Claude rouvre la ligne ; la réponse sonne alors
  un carillon et attend. Elle peut ne pas mentionner une question ou une demande d'autorisation que
  Claude attend, donc ne comptez pas sur elle pour vous l'annoncer quand vous êtes loin du Mac. La
  demande attend toujours dans Claude Code, et LiveBridge n'y répond jamais.
- **À la limite d'utilisation de votre offre ChatGPT**, la voix s'arrête jusqu'à la
  réinitialisation de la limite. Claude Code continue de travailler, et ses réponses attendent.
- **Là où une organisation gère Claude Code**, rien dans LiveBridge ne vous dit qu'une demande
  d'autorisation attend, et certains réglages gérés empêchent le mod de se charger.
- **`/live`** demande `/reload-plugins`, ou de rouvrir la session, dans une session ouverte avant
  l'installation du mod.
- Savoir si la voix a dit un résultat en attente se juge à ses mots, en anglais et en russe
  seulement. La liste complète couvre aussi **Connect over TCP**, les prompts qui n'ont pas été
  tapés, les fournisseurs sans le modèle de résumé et les sessions encore sur un ancien mod.

## Utilisation

Dans la session Claude Code à laquelle vous voulez parler, `/live` la relie à LiveBridge et
`/live off` l'en retire. **Start**, dans la bande au-dessus du prompt ou dans le menu de la barre des
menus, lance l'appel ; **Mute** libère le microphone pendant que l'appel continue, **Stop** met fin à
l'appel, et **Talk here** le passe à la session dans la bande de laquelle vous appuyez. Le menu de la
barre des menus liste les sessions reliées, la conversation de la cible avec la voix, vos minutes et
votre utilisation, et **Settings…** : votre propre prompt pour la voix, combien de temps le silence
garde la ligne ouverte et comment vos sessions atteignent la voix.

[guide.fr.md](guide.fr.md) décrit chaque commande, la bande, le menu et chaque réglage, et ce que la
voix fait de vos demandes et des réponses et questions de Claude.

## Facturation maîtrisée par conception

Une ligne vocale en temps réel coûte tant qu'elle est ouverte, donc LiveBridge ne l'ouvre que pendant
que quelqu'un parle, tant que la réponse de Claude à votre demande peut encore arriver (jusqu'à 2
minutes après chaque transmission), ou pour vous dire la réponse de Claude, une question qu'il vous
pose ou qu'il attend votre approbation. Tant que la ligne est fermée, le microphone n'alimente qu'un
détecteur de niveau sonore sur votre Mac, et aucun son n'est envoyé ; tout son assez fort ouvre la
ligne. Le menu affiche les minutes pendant lesquelles la ligne a été ouverte et la part utilisée de
votre usage Codex et Claude ; la page d'utilisation de votre offre fait foi.
[guide.fr.md](guide.fr.md#facturation-maîtrisée-par-conception) donne chaque règle.

## Confidentialité

En bref : pas de télémétrie, pas de serveur à lui et aucun port réseau, et votre voix, ce que vous
tapez dans une session reliée, ainsi que les réponses et résumés de Claude atteignent OpenAI via
votre codex seulement tant qu'une ligne est ouverte. [privacy.fr.md](privacy.fr.md) énumère chaque
élément qui atteint OpenAI et ses limites, ce que couvre le filtre d'identifiants, chaque requête
vers GitHub et ce que l'application garde sur votre Mac.

[SECURITY.md](../../SECURITY.md) contient le modèle de menace : en bref, tout ce que votre microphone
peut entendre peut devenir une demande que Claude exécute avec le mode de permissions propre à la
session.

## Fonctionnement

[docs/architecture/overview.md](../../docs/architecture/overview.md) décrit les composants, le protocole
entre le mod et l'application, et les flux de messages ;
l'[ADR 0001](../../docs/adr/0001-platform-findings.md) consigne les faits de plateforme sur lesquels
repose la conception.

## Feuille de route et aide recherchée

LiveBridge est aujourd'hui une application Mac, un exécutant (Claude Code) et un fournisseur de
voix (codex avec une connexion ChatGPT). Les trois se rencontrent à des jointures étroites, et
chacune des directions ci-dessous est ouverte aux contributeurs. Les tickets qui les concernent
portent le label
[help wanted](https://github.com/getLiveBridge/LiveBridge/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22) ;
[CONTRIBUTING.md](../../CONTRIBUTING.md#where-to-start) indique les fichiers à lire en premier.

- **Windows et Linux.** L'application de barre des menus, sa page audio et le serveur de socket
  sont liés à macOS. Le protocole entre le mod et l'application est portable ; le mod trouve
  l'application par un chemin de socket macOS et l'ouvre avec la commande `open` de macOS, donc un
  portage demande une application pour la nouvelle plateforme qui parle le même protocole, et un
  changement dans la façon dont le mod la trouve et l'ouvre.
- **D'autres agents comme exécutant**, tels que Codex CLI, Hermes Agent ou Gemini CLI : chacun
  nécessite son propre adaptateur parlant le même protocole que le mod Claude Code.
- **D'autres fournisseurs de voix**, tels que l'API OpenAI Realtime avec votre propre clé d'API ou
  l'API Gemini Live de Google : chacun serait une autre implémentation du protocole temps réel de
  l'application.

## Contribuer

Les contributions sont les bienvenues. Pour tout ce qui dépasse un correctif, ouvrez d'abord un
ticket afin de s'accorder sur la forme avant de commencer le travail. Bons points de départ : les
tickets [help wanted](https://github.com/getLiveBridge/LiveBridge/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22),
les [limitations connues](#limitations-connues) et les directions
[ci-dessus](#feuille-de-route-et-aide-recherchée).

Vous pouvez utiliser des assistants de code : indiquez dans la pull request quelles parties un
outil a générées, lancez `scripts/check.sh` et soyez prêt à expliquer chaque ligne modifiée
([contributions assistées par IA](../../CONTRIBUTING.md#ai-assisted-contributions)).

- [CONTRIBUTING.md](../../CONTRIBUTING.md) : l'organisation du dépôt, la chaîne d'outils, les
  vérifications (`scripts/check.sh`) et les conventions.
- [Formulaires de tickets](https://github.com/getLiveBridge/LiveBridge/issues/new/choose) : signalez un bug ou demandez une fonctionnalité.
- [CODE_OF_CONDUCT.md](../../CODE_OF_CONDUCT.md) : comment nous nous traitons ici.
- [SECURITY.md](../../SECURITY.md) : signalez une vulnérabilité en privé, pas dans un ticket public.
- [CHANGELOG.md](../../CHANGELOG.md) : ce qui a changé dans chaque version.

## Crédits

Le protocole entre le mod et l'application s'est inspiré de
[claude-code-voice-mod](https://github.com/ldk00315-jpg/claude-code-voice-mod). Aucun code ni
texte n'en a été copié.

## Licence

[MIT](../../LICENSE).
