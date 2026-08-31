# Require approval for durable coaching changes

The assistant may analyze, draft, prepare substitutions, and raise warnings autonomously, but
weekly plans, session plans, goals, constraints, and unanticipated live adjustments change only
with athlete approval. A live rule may act without another prompt only when the athlete explicitly
pre-approved that rule, preserving useful automation without silently handing durable coaching
authority to the model.

An approved proposal is bound to an expected record version and idempotency key. Execution rechecks
identity, consent, policy, and staleness, then records the deterministic outcome; conversational
agreement alone is not approval.
