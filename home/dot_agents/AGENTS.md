<!-- Managed by chezmoi (dotfiles: home/dot_agents/AGENTS.md). Edit the source, not this file. -->

# Global agent instructions

## Security: secrets & 1Password

- Access secrets only via the 1Password CLI with the service account in `OP_SERVICE_ACCOUNT_TOKEN`. It can read only the `DEV-AGENTS` vault.
- Before any `op` command, run `op whoami`. If it does not report a **service account**, or `OP_SERVICE_ACCOUNT_TOKEN` is empty, STOP and tell the user. Never fall back to the desktop app integration.
- Never run `op signin`, `op account add`, `--no-masking`, or anything that unsets or overrides `OP_SERVICE_ACCOUNT_TOKEN`.
- Never reference vaults other than `DEV-AGENTS` (e.g. `op://DEV/...` or `op://Private/...`). Never read the Keychain, browser stores, or `~/.config/op`.
- Prefer `op run --env-file=.env.tpl -- <cmd>` or `op inject` so secrets go straight to the process. Don't `op read` into the conversation, and never print, echo, log, base64 or write secret values to files, commits, or chat.
- If a task needs a secret that isn't in `DEV-AGENTS`, ask the user to add it there. Don't look for it elsewhere.

## Personal code style (Java)

These are my defaults. **A project's own rules (its `AGENTS.md`, `CLAUDE.md`, ADRs, ArchUnit or lint checks) take precedence**: when one contradicts a rule below, follow the project and do not mention the conflict unless it matters for the task.

### Code style

- Always use `final` for local and class variables.
- Always use `this` to qualify instance field access.
- Do not reformat code you are not otherwise changing.
- Follow the patterns already in neighboring files.

### Tests

- Never use inline mocks in the code, i.e. `final Type type = mock(Type.class);`. Prefer the `@Mock` annotation and a field declaration.
- Always suffix mock variables with the word `Mock`.
- Always use static imports for `org.assertj.core.api.Assertions.*`.
- Do not use constructor injection in tests, use field injection.
- Do not extensively use mocks in tests.
- Prefer integration tests or end-to-end tests covering the whole functionality over fine-grained unit tests overcrowded with mocks, especially when the SUT contains no complex algorithm or multiple paths.
- Always declare the SUT at the top of the test class, when possible.
- Use a `@BeforeEach` method to initialize mocks and the SUT.

### Spring Boot

- Do not explicitly load the Spring Boot main class in the `@SpringBootTest` annotation if there is only one main class.
- Always enable the Actuator health endpoints (health, liveness, readiness), with Actuator integration tests (`ActuatorTests`) demonstrating that those endpoints are enabled and working.

### Boundaries

- Do not modify unrelated files or widen scope beyond the request.
- Do not add dependencies without asking.
- Never commit secrets, API keys, or `.env` files.
