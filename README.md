# AI Agent Stack

[![CI](https://github.com/alitamtam/ai-agent-stack/actions/workflows/ci.yml/badge.svg)](https://github.com/alitamtam/ai-agent-stack/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Run local LLMs behind an OpenAI-compatible API, with a chat interface, using one
Docker Compose file. Point coding agents such as Aider, or any OpenAI SDK, at it.
The default models are small enough for a CPU-only machine, and inference runs
on your own hardware.

## What's inside

| Service | Role | URL |
| --- | --- | --- |
| [Ollama](https://github.com/ollama/ollama) | Runs the models | `http://localhost:11434` |
| [LiteLLM](https://github.com/BerriAI/litellm) | OpenAI-compatible gateway with API key auth and stable model names | `http://localhost:4000` |
| [Open WebUI](https://github.com/open-webui/open-webui) | Chat interface | `http://localhost:3000` |

```mermaid
flowchart LR
    U([Browser]) --> W[Open WebUI :3000]
    A([Agents and SDKs]) -->|API key| L[LiteLLM :4000]
    W -->|API key| L
    W --> O[Ollama :11434]
    L --> O
    O --> V[(Model volume)]
```

Clients ask for an alias such as `local-coder`, not a specific model, so you can
swap the model behind it without touching them.

## Quick start

You need Docker with Compose v2, `make`, `openssl`, and disk space for roughly
10 GB of images plus the models.

```bash
git clone https://github.com/alitamtam/ai-agent-stack.git
cd ai-agent-stack

make setup    # create .env with random secrets
make up       # start the stack
make models   # download the models
```

Open <http://localhost:3000>. The first account you create becomes the
administrator. Then check the API:

```bash
KEY=$(sed -n 's/^LITELLM_MASTER_KEY=//p' .env)

curl http://localhost:4000/v1/chat/completions \
  -H "Authorization: Bearer $KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "local-coder", "messages": [{"role": "user", "content": "Write a Python hello world"}]}'
```

<details>
<summary>Without make</summary>

```bash
./scripts/setup.sh
docker compose up -d
./scripts/pull-models.sh
```

</details>

## Models

| Config | Alias | Model | Use |
| --- | --- | --- | --- |
| `config.yaml` (default) | `local-coder` | `qwen2.5-coder:1.5b` | Coding |
| | `local-fast` | `gemma3n:e2b` | General chat |
| | `local-tiny` | `qwen2.5-coder:0.5b` | Autocomplete, very low memory |
| `config.large.yaml` | `local-coder` | `qwen2.5-coder:7b` | Coding |
| | `local-thinker` | `qwen3:8b` | Reasoning |
| | `local-vision` | `qwen2.5vl:3b` | Image understanding |
| | `local-embed` | `nomic-embed-text` | Embeddings |

To use the larger set, put `LITELLM_CONFIG=config.large.yaml` in `.env`, then run
`make up` and `make models`.

To add a model, add an entry to the config:

```yaml
  - model_name: my-model
    litellm_params:
      model: ollama_chat/llama3.2:3b
      api_base: http://ollama:11434
```

Then apply it:

```bash
docker compose restart litellm
make models
```

LiteLLM also supports [hosted providers](https://docs.litellm.ai/docs/providers).
Requests to those models do leave your machine.

## Connect your tools

Use base URL `http://localhost:4000/v1` and your `LITELLM_MASTER_KEY`.

**Aider**

```bash
export OPENAI_API_BASE=http://localhost:4000/v1
export OPENAI_API_KEY=$(sed -n 's/^LITELLM_MASTER_KEY=//p' .env)
aider --model openai/local-coder
```

**OpenAI Python SDK**

```python
import os
from openai import OpenAI

client = OpenAI(
    base_url="http://localhost:4000/v1",
    api_key=os.environ["LITELLM_MASTER_KEY"],
)
response = client.chat.completions.create(
    model="local-coder",
    messages=[{"role": "user", "content": "Explain Docker volumes briefly"}],
)
print(response.choices[0].message.content)
```

## Configuration

Set these in `.env`, then run `make up`.

| Variable | Default | Purpose |
| --- | --- | --- |
| `LITELLM_MASTER_KEY` | required | API key for LiteLLM |
| `WEBUI_SECRET_KEY` | required | Signs Open WebUI sessions |
| `LITELLM_CONFIG` | `config.yaml` | Model config file in `litellm/` |
| `BIND_ADDRESS` | `127.0.0.1` | Interface for LiteLLM and Open WebUI |
| `LITELLM_PORT` | `4000` | LiteLLM host port |
| `WEBUI_PORT` | `3000` | Open WebUI host port |
| `OLLAMA_PORT` | `11434` | Ollama host port (always localhost only) |

To save memory, Ollama keeps one model loaded, handles one request at a time,
and unloads after a minute idle. Change the `OLLAMA_*` values in
`docker-compose.yml` if you have resources to spare.

### NVIDIA GPU

Install the
[NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html),
then start with `make up-gpu` instead of `make up`.

## Commands

| Command | Action |
| --- | --- |
| `make setup` | Create `.env` with random secrets |
| `make up` / `make up-gpu` | Start the stack |
| `make models` | Pull the models in the active config |
| `make down` | Stop the stack, keeping data |
| `make logs` / `make ps` | Follow logs / show status |
| `make update` | Pull newer images; then run `make up` or `make up-gpu` |
| `make validate` | Check the Compose files |

> [!WARNING]
> `docker compose down -v` deletes downloaded models and all Open WebUI data.

## Troubleshooting

| Symptom | Likely cause and fix |
| --- | --- |
| `model not found` | Run `make models`. |
| Authentication error (`400` or `401`) from LiteLLM | The key must match `LITELLM_MASTER_KEY`. Run `make up` after editing `.env`. |
| Port already in use | Change the matching `*_PORT` in `.env`. |
| First reply is slow | The model is loading. Raise `OLLAMA_KEEP_ALIVE` to keep it in memory. |
| Ollama is killed or restarts | Not enough memory. Use a smaller model. |
| A model appears twice in Open WebUI | Expected: it connects to both Ollama and LiteLLM. |
| Connection settings in Open WebUI ignore `.env` | Open WebUI stores some settings in its database. Change them in the admin panel. |

## Security

Everything binds to localhost by default. Read [SECURITY.md](SECURITY.md) before
exposing the stack to a network.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). Models and container images have their own licenses.
