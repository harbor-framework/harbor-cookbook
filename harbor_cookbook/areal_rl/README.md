# areal_rl

Asynchronous RL post-training (GRPO / PPO) on Harbor tasks using [AReaL](https://github.com/areal-project/AReaL).

AReaL integrates Harbor through its unified `EnvBackend` protocol (`areal.experimental.env.harbor:HarborBackend`) and `OpenAIProxyWorkflow`, so you can train directly on any Harbor task directory (`task.toml` + `instruction.md` + `environment/` + `tests/`) without rewriting tasks, agent harnesses, or verifiers:

- **Reuse Harbor harnesses**: Works with host-side (`terminus-2`) and container-side (`codex`, `claude-code`, custom `agent_import_path`) agents via per-episode OpenAI/Anthropic proxy routing.
- **Reuse Harbor sandboxes & verifiers**: Runs Harbor `Trial` and `Verifier` across `docker`, `daytona`, `opensandbox`, or any Harbor-supported environment backend, separating model timeouts from infrastructure failures.
- **Asynchronous & colocated RL**: Supports both single-node colocated AWEX training (SGLang + Megatron / FSDP) and multi-node Ray clusters.

This directory is a pointer. The full integration (`HarborBackend`, `HarborDatasetLoader`, and GRPO recipe) lives in the AReaL repository:

**[AReaL/examples/harbor](https://github.com/areal-project/AReaL/tree/main/examples/harbor)**

## Quick start

Install `harbor` into your AReaL training environment:

```bash
pip install harbor
```

Point `HARBOR_TASKS_DIR` to a local directory of Harbor tasks (such as [`open-thoughts/CodeContests`](https://huggingface.co/datasets/open-thoughts/CodeContests) or [`terminal-bench-2`](https://github.com/laude-institute/terminal-bench-2)) and set a proxy admin key:

```bash
export HARBOR_TASKS_DIR=/path/to/harbor_codecontests
export AREAL_PROXY_ADMIN_KEY="$(python3 -c 'import secrets; print(secrets.token_urlsafe(32))')"
```

Launch the single-node 8-GPU Qwen3-8B colocated AWEX GRPO recipe (from the AReaL root):

```bash
python3 examples/harbor/train.py \
  --config examples/harbor/codecontests_grpo_awex_colocate.yaml
```

Or submit to a Ray cluster via `areal-cli`:

```bash
areal train submit examples/harbor/train.py \
  --config examples/harbor/codecontests_grpo_awex_colocate.yaml \
  --env HARBOR_TASKS_DIR=/shared/datasets/harbor_codecontests \
  scheduler.type=ray
```

Override `agent_name` (e.g., `agent_name=codex` or `agent_name=claude-code`) or `environment_type` (e.g., `environment_type=daytona` or `environment_type=opensandbox`) on the CLI to switch harnesses or sandbox backends.

See the [AReaL README](https://github.com/areal-project/AReaL) and [AReaL Docs](https://areal-project.github.io/AReaL/) for full setup instructions.
