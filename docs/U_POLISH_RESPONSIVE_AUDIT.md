# U-POLISH Responsive Audit

University source was reviewed at the requested compact, medium, and expanded width bands. Only the directory list/detail and Academic Progress have direct seven-width widget coverage; other surfaces are classified as source-reviewed rather than runtime-certified.

| Surface | 320 | 390 | 600 | 768 | 1024 | 1440 | 1920 | Evidence / status |
|---|---|---|---|---|---|---|---|---|
| University root / shell | covered by existing shell/root tests | covered | covered | covered | source review | source review | source review | Existing primary shell and University hierarchy tests |
| Colleges directory list | PASS | PASS | PASS | PASS | PASS | PASS | PASS | Widget test, Light/Dark, RTL/LTR |
| College detail | PASS | PASS | PASS | PASS | PASS | PASS | PASS | Widget test, Light/Dark, RTL/LTR; staff section header overflow fixed |
| College portal / departments / staff | source review | source review | source review | source review | source review | source review | source review | Bounded to 1200 px; list/row detail pattern |
| Department / staff detail | source review | source review | source review | source review | source review | source review | source review | Single-column, constrained Horus page; existing route/provider contracts |
| Transcript | source review | source review | source review | source review | source review | source review | source review | Horus page capped at 960 px; semantic rows wrap naturally |
| Academic Progress | PASS | PASS | PASS | PASS | PASS | PASS | PASS | Existing Academic Progress widget test |
| Action Plan | source review | source review | source review | source review | source review | source review | source review | Bounded at 960 px; record list remains one column |
| Exam Schedule | source review | source review | source review | source review | source review | source review | source review | Bounded at 960 px; metadata/action rows use Wrap |
| Registration | source review | source review | source review | source review | source review | source review | source review | Inner content capped at 960 px; scroll/list flow unchanged |
| Schedule Builder | source review | existing test | source review | existing test | source review | source review | source review | Existing responsive conflict/layout widget tests at 360 and 768 px |
| Operations / Finance | source review | source review | source review | source review | source review | source review | source review | Existing bounded pages and wrapped controls; no new operation added |

`source review` means structure/constraints were inspected at the width class; it does not claim a pixel/device run or a per-screen automated width matrix. There is no known important overflow in the migrated detail/list surfaces after the college detail regression fix. Device visual certification remains blocked.
