def kind: if length > 1 then "replace" else .[0] end;

[.resource_changes[]? | .change.actions | kind | select(. != "no-op" and . != "read")] as $resources
| [.output_changes // {} | .[] | .actions | kind | select(. != "no-op")] as $outputs
| {
    unit: $unit,
    status: (if ($resources + $outputs | length) > 0 then "changed" else "unchanged" end),
    resources: ($resources | group_by(.) | map({key: .[0], value: length}) | from_entries),
    outputs: ($outputs | length)
  }
