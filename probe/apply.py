"""Apply one test variant, one response delay and one product mutation."""
import sys

variant, inject, mutation = sys.argv[1:4]
TEST = (
    "tests/end2end/screens/table/view_table_edit/"
    "edit_table_document_title_validation/test_case.py"
)
ROUTER = "strictdoc/server/routers/main_router.py"
CLIENT = "strictdoc/features/table/assets/table_view_edit.js"


def edit(path, pairs, start=None, end=None):
    with open(path, encoding="utf-8", newline="") as f:
        text = f.read()
    crlf = "\r\n" in text
    text = text.replace("\r\n", "\n")
    a = text.index(start) if start else 0
    b = text.index(end, a) if end else len(text)
    body = text[a:b]
    for old, new in pairs:
        assert body.count(old) == 1, (path, body.count(old), old)
        body = body.replace(old, new)
    with open(path, "w", encoding="utf-8", newline="") as f:
        text = text[:a] + body + text[b:]
        f.write(text.replace("\n", "\r\n") if crlf else text)


ONE_SHOT = '''            assert (
                self.get_attribute(
                    title,
                    "data-validation-error",
                    hard_fail=False,
                )
                or ""
            ) != "true"
'''
if variant == "issue":
    edit(
        TEST,
        [
            (
                ONE_SHOT,
                "            self.assert_element_not_present(\n"
                "                '[data-testid=\"document-title-field\"]'\n"
                "                '[data-validation-error=\"true\"]'\n"
                "            )\n",
            )
        ],
    )
elif variant == "fix":
    anchor = (
        '            self.assert_text("Corrected document", selector=title)\n'
    )
    edit(
        TEST,
        [(anchor, "            self.assert_element_not_present(editor)\n" + anchor)],
    )
else:
    assert variant == "main", variant

ok = "        write_document_to_file(document)\n"
err = "            return HTMLResponse(content=error_text, status_code=422)\n"
pairs = []
if inject in ("ok", "both"):
    pairs.append((ok, "        __import__('time').sleep(1)\n" + ok))
if inject in ("err", "both"):
    pairs.append((err, "            __import__('time').sleep(1)\n" + err))
if pairs:
    edit(ROUTER, pairs, "def table__update_document_config_field(", "@read_router")

if mutation == "keep-error":
    edit(
        CLIENT,
        [("                    cell.removeAttribute('data-validation-error');\n", "")],
        "async function performInlineCellSave(",
        "renderInlineFieldErrors(form, cell, response, html);",
    )
else:
    assert mutation == "none", mutation
