# UsulTest.Objectives in Plain English

Source: [`formal/lean/UsulTest/Objectives.lean`](../../../formal/lean/UsulTest/Objectives.lean)

These checks run the audit of `Usul.Objectives` on small cases, including ones that must fail or be refused. The annotations are illustrations, not reviewed readings, and the user objectives are invented and attributed to no source.

| Group | What is checked |
| --- | --- |
| Rulings and their context | Forbidding food with najāsa coheres. Carrying the same ruling over to someone who must eat it to live is a tension; obliging it there coheres. Forbidding the ending of a life to relieve hardship coheres. |
| Uncertainty | A doubt that doesn't matter leaves the finding standing, and one that does unsettles it. Religion against life is unsettled while its order is disputed. Wealth against honour, and life against life, are unsettled. With no spec or no annotation there is no pass. |
| What counts | A cancelled interest supports nothing on any stance. An unattested necessity counts only as each stance allows; an unattested need, on none. |
| Scope | A taʿabbudī act is out of scope. If that is itself disputed, the finding is unsettled. |
| The audit can fail | For every pair of purposes and every ruling, the contrary ruling gets the contrary finding, and every purpose convicts some ruling. |
| A user's declaration | It decides on its own terms and is marked as stipulated. Beside sourced objectives it decides only where they are silent, and against them it can only unsettle. |
| Refused declarations | A cycle, an objective before itself, an unwritten transitive pair, a repeated name, a pair outside the list, and a blank basis. |

## In one line

The audit catches the ruling that lost its exception, stays undecided where the inputs are, and refuses a malformed set of user objectives.
