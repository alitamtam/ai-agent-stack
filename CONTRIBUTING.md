# Contributing

Contributions are welcome. For larger changes, open an issue first.

1. Fork the repository and create a branch.
2. Run `make setup`, make your change, and test it with `make up`.
3. Run `make validate`, and `shellcheck scripts/*.sh` if you touched a script.
4. Open a pull request explaining what changed and why.

## Guidelines

- The default config must keep working on a CPU-only machine.
- Ollama entries in `litellm/*.yaml` need the `ollama/` or
  `ollama_chat/` prefix, so `make models` can find them.
- Document new environment variables in `.env.example` and the README.
- Never commit `.env` or any real key.
