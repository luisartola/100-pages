# Software Development Techniques: Effects on Economic Variables

## Emergent Design (Polymorphism and Abstraction)

Introducing abstractions only when duplication or variation demands them, rather than speculating about future needs upfront.

Value: You deliver exactly the abstractions the system needs, shaped by real usage rather than guesses. Features fit actual requirements more closely.

Cost: Early iterations are cheaper because you skip speculative architecture. Later changes cost less than reworking wrong abstractions.

Risk: Reduces the chance of building the wrong structure. The design stays responsive to new information.

Debt: Keeps debt low by preventing premature generalization, which is itself a form of debt. Refactoring happens in small, continuous steps.

Liquidity: High. Each small design improvement is a self-contained change. You can ship increments without waiting for a grand architecture to solidify.


## Feature Toggles

Runtime switches that activate or deactivate functionality without deploying new code, allowing incomplete features to exist in production safely.

Value: You can release partial features to subsets of users and measure actual outcomes before full rollout.

Cost: Adds operational overhead: toggle management, cleanup of old toggles, and testing of multiple code paths.

Risk: Decouples deployment from release. A bad feature can be switched off in seconds rather than requiring a rollback.

Debt: Toggles left in place accumulate as dead branches and conditional complexity. Disciplined removal is essential.

Liquidity: Very high. You can ship code to production continuously, gating visibility independently from deployment cadence.


## Trunk-Based Development

All developers commit to a single shared branch, integrating their work at least daily, with no long-lived feature branches.

Value: Features reach users faster because integration delays disappear. Feedback loops shorten.

Cost: Requires investment in automated testing and CI infrastructure. Reduces the hidden cost of merge conflicts and integration phases.

Risk: Small, frequent integrations surface problems within hours rather than weeks. Each commit is low-risk because the blast radius is small.

Debt: Conflicts between parallel streams of work get resolved immediately, preventing structural drift that causes accidental complexity.

Liquidity: The highest among branching strategies. Every commit is a potential release candidate, making single-feature transactions trivial.


## Branch by Abstraction

Not branching using the version control system.
Replacing a component by introducing an abstraction layer, building the new implementation behind it, and switching over when ready.

Value: The system keeps working throughout the replacement. Users experience no interruption, and you can validate the new implementation incrementally.

Cost: You pay for the abstraction layer and temporary coexistence of old and new implementations. This is typically cheaper than a big-bang rewrite.

Risk: You can fall back to the old implementation at any point. The migration is reversible until you remove the old code.

Debt: Temporary duplication exists during the transition. If you neglect cleanup, the abstraction layer itself becomes debt.

Liquidity: Enables large replacements to happen as a series of small, independently deployable steps rather than one blocking transaction.


## Parallel Change

Expanding an interface to support both old and new behavior, migrating all consumers, then contracting by removing the old behavior.

Value: Consumers continue working uninterrupted throughout the change. No coordinated cutover is required.

Cost: You implement the change in three phases (expand, migrate, contract) rather than one. Each phase is small, but there are more steps.

Risk: Each phase is independently deployable and reversible. A failure in migration affects only the migrated consumers, not all of them at once.

Debt: The expanded interface is temporary debt. If contraction is delayed, the system carries unnecessary duplication.

Liquidity: Breaks a breaking change into non-breaking increments. Each increment can ship on its own schedule.


## User Stories and Functional Slicing

Decomposing work into thin vertical slices that each deliver a user-visible behavior, rather than horizontal layers or technical tasks.

Value: Every delivery produces something a user can react to. Feedback arrives per slice, not per project.

Cost: Slicing well requires upfront thinking about what constitutes a minimal useful behavior. Execution cost per slice is low.

Risk: Each slice is small enough to validate independently. Wrong directions are caught after days of work, not months.

Debt: Vertical slices force you to address integration across layers early, preventing hidden structural shortcuts from accumulating.

Liquidity: The primary technique for increasing transaction frequency. Thinner slices mean more deliveries per unit of time.


## Walking Skeleton

A tiny end-to-end implementation that traverses the full architecture, deployed to a real environment, before any feature is fleshed out.

Value: Proves the architecture works with real infrastructure. Gives the team a deployable baseline from day one.

Cost: Front-loads integration effort. The skeleton itself delivers almost no user-facing functionality.

Risk: Surfaces architectural and infrastructure risks at the start of the project, when they are cheapest to address.

Debt: Establishes the deployment pipeline and structural patterns early, reducing the chance of shortcuts that accumulate later under deadline pressure.

Liquidity: Once the skeleton exists, every subsequent feature can be added and deployed independently. It removes the cold-start problem.


## Story Mapping

Arranging user activities and tasks on a two-dimensional map: narrative flow horizontally, priority vertically. Releases are horizontal slices across the map.

Value: Makes explicit which subset of the full experience you are delivering in each release. Stakeholders can see trade-offs visually.

Cost: Requires a collaborative workshop to build and maintain the map. The ongoing cost is low once established.

Risk: Reveals gaps and dependencies between stories before development begins. Teams discover missing pieces early.

Debt: Does not directly affect technical debt, but well-sequenced releases reduce the pressure to cut structural corners.

Liquidity: Helps teams identify the thinnest possible release that still tells a coherent user story, increasing delivery frequency.


## Hamburger Method

A slicing technique that breaks a single story into layers (interface, business logic, data) and then identifies the thinnest combination that delivers value.

Value: Forces the team to find the smallest increment that is still meaningful to a user, rather than delivering one layer at a time.

Cost: Slightly more effort in planning. Significantly less effort wasted on over-built layers that may never be needed.

Risk: Each thin combination is fast to build and easy to validate. If assumptions are wrong, less work is discarded.

Debt: By delivering only the needed layers at minimum depth, you avoid building unnecessary infrastructure that becomes maintenance burden.

Liquidity: Produces very small deliverable units, directly increasing the number of transactions you can execute in a given period.


## Impact Mapping

A goal-oriented planning technique that maps business goals to actors, to the behaviors you want from those actors, to the deliverables that might produce those behaviors.

Value: Ties every piece of work to a measurable business outcome. Makes it possible to stop delivering once the goal is met rather than completing a scope.

Cost: Adds planning overhead upfront. Reduces total cost by preventing delivery of features that do not contribute to outcomes.

Risk: Provides explicit assumptions about why a feature should work. When metrics prove an assumption wrong, you stop early.

Debt: Indirectly reduces debt by limiting the volume of code written. Less unnecessary code means less to maintain.

Liquidity: Frames deliverables as experiments rather than commitments. Each experiment is small and independently measurable, supporting frequent delivery.

