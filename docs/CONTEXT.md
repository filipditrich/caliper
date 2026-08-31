# Health and fitness assistant

The language of the personal system that replaces Filip's local fitness workspace and makes his
health and training history available to an assistant.

## Language

**Athlete**:
Filip, the sole person whose goals, constraints, health signals, training, and history the initial
product represents.
_Avoid_: User, account, customer

**Assistant**:
The product's persistent AI collaborator for discussing, planning, guiding, and reviewing the
athlete's health and fitness work.
_Avoid_: Agent, chatbot

**Core record**:
The product-owned, canonical history of the athlete's goals, constraints, plans, training,
observations, and coaching decisions.
_Avoid_: Fitness folder, Markdown store, assistant memory

**Fitness workspace**:
The existing local `fitness/` folder, its Markdown records, chat-based agents, and supporting CLI
workflow that the product is intended to replace.
_Avoid_: App, product

**Training session**:
The exercise-level plan and actual performance record for one coherent training occasion.
_Avoid_: Activity, Strava activity, Whoop workout

**Training modality**:
The primary form of a training session: strength, running, other endurance or cardio, mobility, or
recovery.
_Avoid_: Sport type, activity type

**External activity**:
A wearable or publication-service record associated with a training session, such as a Whoop
workout or Strava activity.
_Avoid_: Training session

**External recorder**:
A source application or wearable expected to capture the physiological occurrence of a Training
session.
_Avoid_: Performance record, Exercise ledger

**Publication route**:
The one configured path responsible for creating or updating the session's published activity.
_Avoid_: External recorder, simultaneous publishers

**Training goal**:
A time-bounded outcome the athlete wants the product to help advance.
_Avoid_: Preference, constraint

**Training emphasis**:
The one current goal that takes priority when several training goals compete.
_Avoid_: Only goal, permanent priority

**Training block**:
An optional time-bounded strategy that organizes training around the current emphasis and other
prioritized goals.
_Avoid_: Program, permanent plan

**Training week**:
An optional Athlete-local calendar grouping for weekly intent, load, and Training sessions.
_Avoid_: Seven-day rolling window

**Exercise**:
A stable product-owned identity for one recognizable training movement or activity.
_Avoid_: Provider activity type, free-form exercise name

**Exercise variant**:
A meaningfully distinct execution of an Exercise identified by equipment, grip, stance, side, or
another coaching-relevant dimension.
_Avoid_: Alias, arbitrary spelling

**Prescription**:
The planned target for one modality-specific Training-session item in an exact plan revision.
_Avoid_: Performed result, current recommendation

**Performance record**:
The separate account of what the Athlete actually performed during one Training session.
_Avoid_: Updated plan, provider workout

**Coaching constraint**:
A safety, clinical, practical, or athlete-chosen boundary that a plan or recommendation must not
violate.
_Avoid_: Goal, suggestion

**Health signal**:
An authorized provider measurement or athlete observation with a defined purpose, semantics,
provenance, freshness policy, and privacy treatment.
_Avoid_: All available health data, raw metric

**Provider observation**:
An immutable version of a fact imported from WHOOP or HealthKit, retaining its source identity and
provenance even when a newer version or deletion arrives.
_Avoid_: Product result, current value

**Weigh-in**:
A derived grouping of body-mass, body-fat, and lean-mass Provider observations from one source and
device within one short measurement interval.
_Avoid_: Daily average, destructively deduplicated sample

**Material revision**:
A retained change to a durable product-owned concept whose prior value and reason remain relevant
to coaching history.
_Avoid_: Provider observation, overwrite

**Derived metric**:
A recomputable, versioned calculation over identified source revisions.
_Avoid_: Provider observation, editable fact

**Intake entry**:
A recorded consumption event containing the known calorie, macronutrient, and water amounts.
_Avoid_: Food database item, nutrition note

**Intake preset**:
A reusable personal template for creating a recurring intake entry.
_Avoid_: Recipe, global food record

**Assistant context**:
The permitted subset of the core record and external-source data supplied to the assistant for one
interaction or task.
_Avoid_: Database, all data, Strava data

**Conversation**:
A searchable interaction history with the assistant that may contain discussion, proposals, and
uncorrected statements but is not itself durable coaching truth.
_Avoid_: Coaching memory, core record

**Coaching memory**:
The durable narrative understanding retained to make future coaching continuous and personal.
_Avoid_: Chat history, structured core record

**Memory document**:
The Athlete's versioned Markdown record of nuanced preferences, recurring context, coaching
patterns, and useful narrative summaries.
_Avoid_: `memory.md` file, transcript, database of memory atoms

**Command proposal**:
The assistant's persisted description of one exact durable or external change before it has
authority to execute.
_Avoid_: Action, draft text

**Approval**:
The athlete's acceptance of a command proposal against a specific current record version.
_Avoid_: Conversation agreement, implicit consent
