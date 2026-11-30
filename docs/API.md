# ARTEX API — the endpoints that matter

Base: `http://127.0.0.1:8899`. Auth: `Authorization: Bearer <token>` (see `scripts/token.sh`).
All bodies are JSON. Paths below are the ones actually used when driving an engagement; there are
many more (agents, skills, MCP, intercepts) that you will not need.

## Health / auth

| Method | Path | Notes |
|---|---|---|
| GET | `/api/health` | `{"ok":true,"service":"artex"}` — no auth |
| GET | `/api/auth/status` | whether a password is set |
| POST | `/api/auth/login` | `{username,password}` — only if you know the UI password |

Token handling beats the password: `jwt.key` (32 bytes) signs HS256 tokens with `{"sub":"ARTEX"}`.

## Tasks

| Method | Path | Body / notes |
|---|---|---|
| GET | `/api/tasks` | list, includes the `active` task id |
| POST | `/api/tasks` | `{name, description, goal, llm_profile_id}` — **the only way description/goal take effect**; PATCH silently ignores them |
| GET | `/api/tasks/{id}` | details + token counters |
| PATCH | `/api/tasks/{id}` | partial metadata (does not reliably set description/goal) |
| POST | `/api/tasks/{id}/control` | `{action:"pause"\|"resume"\|"cancel"}` |
| DELETE | `/api/tasks/{id}` | remove |
| GET/POST | `/api/tasks/{id}/scope` | `{"kind":"subdomain","value":"api.example.com","source":"agent","reason":"..."}` — field is `value`, not `domain` |
| GET | `/api/tasks/{id}/goals` | goal nodes |
| GET/POST | `/api/tasks/{id}/constraints` | hard rules for the agent |

## Exploration

| Method | Path | Notes |
|---|---|---|
| GET | `/api/exploration/findings?task_id=N` | promoted findings |
| GET | `/api/exploration/findings/{id}` | one finding |
| PATCH | `/api/exploration/findings/{id}` | adjust severity/status |
| GET | `/api/exploration/findings/{id}/deepen` | ask for a deeper pass (POST) |
| GET | `/api/exploration/activity?task_id=N` | event stream |
| GET | `/api/exploration/nodes` | raw graph |
| GET | `/api/exploration/frontier` | what the planner may explore next |

## LLM

| Method | Path | Notes |
|---|---|---|
| GET | `/api/llm/profiles` | profile rows (provider, model, effort, max_tokens) |
| PUT | `/api/tasks/{id}/llm` | bind a task to a profile |
| POST | `/api/llm/test` | one-shot provider check |
| GET | `/api/llm/records`, `/api/llm/retry-policy` | debugging |

## Browser / traffic

| Method | Path | Notes |
|---|---|---|
| GET | `/api/traffic/hosts`, `/api/traffic/exchange` | proxied traffic capture |
| GET | `/api/tools` | available tools for this build |

## Direct database

Some things have no endpoint and are simpler in SQL (`scripts/db.sh`):

```sql
-- steer a running task
insert into exploration_nodes (exploration_id, kind, payload, priority, state, origin, created_at, updated_at)
select exploration_id, 'fact',
       jsonb_build_object('summary','...','detail','...','confidence','observed','priority',10),
       10, 'confirmed', 'manual', now(), now()
from tasks where id = <task_id>;

-- what is happening right now
select id, kind, state, left(payload->>'summary',120)
from exploration_nodes
where exploration_id = (select exploration_id from tasks where id = <task_id>)
order by id desc limit 20;

-- spend
select count(*), sum(input_tokens)/1000 as kin, sum(output_tokens)/1000 as kout
from llm_usage where task_id = '<task_id>';
```

Tables worth knowing: `tasks`, `explorations`, `exploration_nodes`, `activity`, `findings`,
`llm_usage`, `llm_records`, `task_scope`, `llm_profiles`, `assets`.
