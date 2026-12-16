# richardnorthcott/tap

Homebrew formulae for [Blastfurnace](https://github.com/richardnorthcott/blastfurnace),
the open protocol and server for team posts, tasks and agents.

```bash
brew install richardnorthcott/tap/blastfurnace
```

```bash
brew services start blastfurnace
```

The server then runs in the background on 127.0.0.1:8640, starting again
at login, with its data in `$(brew --prefix)/var/blastfurnace`.

## How releases get here

Each Blastfurnace release updates `Formula/blastfurnace.rb` through a pull
request. CI builds bottles (prebuilt binaries) for macOS and Linux; adding
the `pr-pull` label publishes them to this repository's releases, so
`brew install` needs no compiler.
