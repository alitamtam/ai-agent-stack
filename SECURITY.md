# Security

## Reporting a vulnerability

Please do not open a public issue. Use **Security → Report a vulnerability** on
the GitHub repository. Vulnerabilities in Ollama, LiteLLM or Open WebUI
themselves should go to those projects.

## Before exposing the stack

Services bind to `127.0.0.1` by default. If you change `BIND_ADDRESS`:

- Replace the placeholder secrets (`make setup` generates random ones).
- Create the first Open WebUI account before exposing it: that account becomes
  the administrator.
- Put a TLS reverse proxy in front of it. Traffic is plain HTTP otherwise.
- Do not publish Ollama's port: its API has no authentication.
- Pin image versions. The Compose file follows moving tags.
