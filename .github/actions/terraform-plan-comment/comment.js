const fs = require("node:fs/promises");
const path = require("node:path");

const MARKER = /^<!-- terraform-plan:(.+?) -->/;
const TEXT_LIMIT = 60000;

const COMMENTS = `
  query($owner: String!, $repo: String!, $number: Int!, $cursor: String) {
    repository(owner: $owner, name: $repo) {
      pullRequest(number: $number) {
        comments(first: 100, after: $cursor) {
          pageInfo { hasNextPage endCursor }
          nodes { id databaseId body url isMinimized viewerDidAuthor }
        }
      }
    }
  }
`;
const MINIMIZE = `
  mutation($id: ID!) {
    minimizeComment(input: { subjectId: $id, classifier: OUTDATED }) { clientMutationId }
  }
`;
const UNMINIMIZE = `
  mutation($id: ID!) {
    unminimizeComment(input: { subjectId: $id }) { clientMutationId }
  }
`;

const marker = (key) => `<!-- terraform-plan:${key} -->`;

const counts = ({ resources = {} }) => ({
  add: resources.create ?? 0,
  change: resources.update ?? 0,
  destroy: resources.delete ?? 0,
  replace: resources.replace ?? 0,
});

const existingComments = async (github, variables) => {
  const comments = new Map();

  let cursor = null;
  do {
    const { repository } = await github.graphql(COMMENTS, {
      ...variables,
      cursor,
    });
    const { nodes, pageInfo } = repository.pullRequest.comments;

    for (const node of nodes) {
      const match = node.viewerDidAuthor && node.body.match(MARKER);
      if (match) comments.set(match[1], node);
    }

    cursor = pageInfo.hasNextPage ? pageInfo.endCursor : null;
  } while (cursor);

  return comments;
};

const unitBody = (entry, text, run) => {
  const n = counts(entry);
  const truncated = text.length > TEXT_LIMIT;
  return [
    marker(entry.unit),
    `### \`${entry.unit}\``,
    "",
    `**${n.add}** to add, **${n.change}** to change, **${n.destroy}** to destroy, **${n.replace}** to replace, **${entry.outputs}** output changes`,
    "",
    "<details open>",
    "<summary>Plan</summary>",
    "",
    "```",
    truncated ? text.slice(0, TEXT_LIMIT) : text,
    "```",
    "",
    "</details>",
    ...(truncated
      ? [
          "",
          `Output truncated, see the [workflow run](${run}) for the full plan.`,
        ]
      : []),
  ].join("\n");
};

const summaryBody = (report, urls, sha, run) => {
  const rows = report.map((entry) => {
    if (entry.status === "failed")
      return `| \`${entry.unit}\` | [failed](${run}) | | | | | |`;

    if (entry.status === "unchanged")
      return `| \`${entry.unit}\` | no | | | | | |`;

    const n = counts(entry);
    const changed = urls.has(entry.unit)
      ? `[yes](${urls.get(entry.unit)})`
      : "yes";

    return `| \`${entry.unit}\` | ${changed} | ${n.add} | ${n.change} | ${n.destroy} | ${n.replace} | ${entry.outputs} |`;
  });

  return [
    marker("summary"),
    "## Terraform plan",
    "",
    "| Unit | Changed | Add | Change | Destroy | Replace | Outputs |",
    "| --- | --- | --- | --- | --- | --- | --- |",
    ...rows,
    "",
    `Planned \`${sha.slice(0, 7)}\` in [this workflow run](${run}).`,
  ].join("\n");
};

const makeUpsertComment =
  (comments, github, owner, repo) => async (key, body) => {
    const existing = comments.get(key);
    if (existing) {
      if (existing.isMinimized)
        await github.graphql(UNMINIMIZE, { id: existing.id });

      await github.rest.issues.updateComment({
        owner,
        repo,
        comment_id: existing.databaseId,
        body,
      });
      return existing.url;
    } else {
      const { data } = await github.rest.issues.createComment({
        owner,
        repo,
        issue_number: number,
        body,
      });
      comments.set(key, {
        id: data.node_id,
        databaseId: data.id,
        url: data.html_url,
        isMinimized: false,
      });
      return data.html_url;
    }
  };

const makeHideComment = (comments, github) => async (key) => {
  const existing = comments.get(key);
  if (existing && !existing.isMinimized)
    await github.graphql(MINIMIZE, { id: existing.id });
};

module.exports = async ({ github, context, core }) => {
  const { owner, repo } = context.repo;
  const number = context.payload.pull_request.number;
  const sha = context.payload.pull_request.head.sha;
  const run = `${context.serverUrl}/${owner}/${repo}/actions/runs/${context.runId}`;

  const { data: pull } = await github.rest.pulls.get({
    owner,
    repo,
    pull_number: number,
  });
  if (pull.head.sha !== sha) {
    core.notice(
      `Skipping comments: plan is for ${sha} but the pull request is now at ${pull.head.sha}`,
    );
    return;
  }

  const reportDir = process.env.REPORT;
  const report = JSON.parse(
    await fs.readFile(path.join(reportDir, "report.json"), "utf8"),
  );

  const comments = await existingComments(github, { owner, repo, number });
  const upsert = makeUpsertComment(comments, github, owner, repo);
  const hide = makeHideComment(comments, github);

  if (!comments.has("summary"))
    await upsert("summary", summaryBody(report, new Map(), sha, run));

  const changed = report.filter((entry) => entry.status === "changed");
  const urls = new Map();
  for (const entry of changed) {
    const text = await fs.readFile(
      path.join(reportDir, entry.unit, "plan.txt"),
      "utf8",
    );
    urls.set(
      entry.unit,
      await upsert(entry.unit, unitBody(entry, text.trim(), run)),
    );
  }

  for (const key of comments.keys()) {
    if (key !== "summary" && !urls.has(key)) await hide(key);
  }

  await upsert("summary", summaryBody(report, urls, sha, run));
};
