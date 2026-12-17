---
name: nave
description: Run commands with a specific Node.js version using nave. Use this when you need to run or test code in a Node.js version other than the node on the PATH, compare behavior across Node.js versions, or use the version that a project's .naverc or .nvmrc file names.
---

# nave

Nave runs commands in a subshell that uses a given Node.js version.
It downloads and installs the version the first time you use it.

## Run one command in a Node.js version

```bash
nave use <version> <command> [args...]
```

Examples:

```bash
nave use 22 node -v
nave use lts npm test
nave use 18.20.4 node script.js --flag
```

Nave passes each argument to the command as-is. To use shell syntax
(pipes, `&&`, redirects, globs), run a shell:

```bash
nave use 20 bash -c 'npm ci && npm test 2>&1 | tail -n 20'
```

## Rules for agents

- Always give a command after the version. `nave use <version>`
  with no command starts an interactive shell, and it waits for
  input.
- Each `nave use` call is a new process. The Node.js version does
  not stay set after the command exits. Put `nave use <version>`
  before each command that must use that version.
- When you name an environment (`nave use <name> <version> ...`),
  always give the version. If the named environment does not exist
  and you give no version, nave asks for one and waits for input.
- Do not run `nave usemain`. It replaces the system Node.js in
  `/usr/local`. Use it only if the user asks for it.
- The first use of a version downloads it, so it needs network
  access. `nave install <version>` downloads a version without
  running anything.

## Version strings

- `x.y.z`: an exact version, for example `20.11.1`
- `x.y` or `x`: the latest version in that line, for example `20`
- `lts`: the latest LTS (long-term support) version
- `lts/<name>`: the latest version of a named LTS line, for example
  `lts/iron`
- `latest`: the latest version

## Use the project's Node.js version

If the project has a `.naverc` or `.nvmrc` file, use `nave auto`:

```bash
nave auto <dir> <command> [args...]
nave auto . npm test
```

Nave walks up from `<dir>` to find the file, and stops at a folder
that contains `.git`. If it finds no file, it runs the command with
no nave environment (the default node on the PATH).

## Test across versions

```bash
for v in 18 20 22 latest; do
  echo "node $v"
  nave use "$v" npm test || echo "FAILED on node $v"
done
```

## Other commands

- `nave ls`: list installed versions and named environments
- `nave ls-remote`: list versions that you can install
- `nave latest`, `nave lts`: print the version that the string
  resolves to
- `nave exit <command>`: run a command with no nave environment

## Inside a nave environment

Nave sets `NAVEVERSION` to the Node.js version in use, and `NAVE` to
a description of the environment. `npm install -g` installs into the
prefix of that version, not the system prefix. Set `NAVE_NPX=1` to
add the project's `node_modules/.bin` to the PATH.
