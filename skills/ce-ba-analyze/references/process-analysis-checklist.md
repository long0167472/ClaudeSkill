# Process Analysis Checklist (self-contained)

Use for the As-Is and To-Be process maps. The goal is an honest current-state picture before proposing change.

## As-Is (current state)
- **Steps:** the actual sequence of activities, in order.
- **Actors per step:** who does each step (swimlane view).
- **Handoffs:** where work passes between actors/systems — these are failure-prone.
- **Bottlenecks:** steps that stall, queue, or depend on a single person/system.
- **Exception paths:** what happens when the happy path fails (rejection, retry, escalation).
- **Manual vs automated:** which steps are manual today.
- **Pain points:** delays, rework, ambiguity, duplicate effort.

## To-Be (target state)
- **Changed steps:** what is added, removed, reordered, or automated.
- **Resolved pain:** which As-Is bottleneck/handoff each change addresses.
- **New exception handling:** how the target flow handles failures.
- **Constraints respected:** compliance/PII/region rules still honored.

## Variant overlay
- For each region/user-type/config variant, note where the flow diverges and why.
- Do not collapse SIEL India and SEA/US into one flow if they differ.

## Quality bar
- Every bottleneck/handoff in As-Is is either addressed in To-Be or explicitly accepted.
- Exception paths exist for each major failure point.
- A Mermaid `flowchart` or swimlane is included when the flow has 4+ steps or branching.
