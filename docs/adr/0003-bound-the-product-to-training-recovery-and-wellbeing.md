# Bound the product to training, recovery, and wellbeing

The product may use sleep, recovery, body composition, nutrition, symptoms, pain, and injury context
to support the athlete's goals, but it will not diagnose conditions or act as medical care. A broad
personal-health product would expand the safety, privacy, and clinical burden before the core
training workflow is understood, while a workout-only product would discard context needed for
concrete coaching.

This boundary is enforced outside prompts through deterministic scope and red-flag rules, permitted
context and tools, typed output checks, and command validation. High-risk or disallowed medical
requests receive fixed escalation guidance and no mutating tools.
