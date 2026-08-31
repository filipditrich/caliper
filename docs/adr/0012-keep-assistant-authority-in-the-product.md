# Keep assistant authority in the product

The product backend, not a model provider or autonomous agent thread, owns context assembly,
coaching memory, typed tools, approval enforcement, and durable commits. Models produce proposals
that deterministic product commands validate and apply; provider thread state is never canonical.
This preserves the permission model, disclosure limits, audit history, portability, and the ability
to change models without surrendering product state.

Each turn starts from bounded product-owned context and may call narrow typed read tools for
additional domain data; models never receive generic database access or a whole-record dump. Every
durable command persists a deterministic preview and moves through approval, stale-state and policy
checks, execution, and recorded outcome.
