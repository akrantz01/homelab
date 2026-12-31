def count: if . == null then "" else tostring end;

def changed:
  if . == null then ""
  elif (.add + .change + .remove + .import) > 0 then "yes"
  else "no"
  end;

"## Terraform apply",
"",
"| Unit | Result | Changed | Add | Change | Destroy | Import |",
"| --- | --- | --- | --- | --- | --- | --- |",
(sort_by(.unit)[] | "| `\(.unit)` | \(.result) | \(.changes | changed) | \(.changes.add | count) | \(.changes.change | count) | \(.changes.remove | count) | \(.changes.import | count) |")
