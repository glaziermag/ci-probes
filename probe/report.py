"""Turn the results files of all jobs into one table for the run page."""
import glob

rows = {}
for path in sorted(glob.glob("all/*/results.txt")):
    with open(path, encoding="utf-8") as f:
        for line in f:
            system, inject, mutation, variant, passed, runs = line.strip().split("|")
            rows.setdefault((system, inject, mutation), {})[variant] = f"{passed} of {runs}"

NAMES = {
    ("none", "none"): "no delay",
    ("ok", "none"): "200 response 1 s late",
    ("both", "none"): "422 and 200 responses 1 s late",
    ("none", "keep-error"): "no delay, client keeps data-validation-error (defect added on purpose)",
}
print("Runs of `edit_table_document_title_validation` that pass, strictdoc 5737acae:\n")
print("| System | Condition | test on `main` | poll of the attribute | wait for the editor |")
print("|---|---|---|---|---|")
for (system, inject, mutation), cells in sorted(rows.items()):
    print(
        f"| {system} | {NAMES[(inject, mutation)]} | {cells.get('main', '')} |"
        f" {cells.get('issue', '')} | {cells.get('fix', '')} |"
    )
