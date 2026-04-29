# GitHub GraphQL Notes

Orbit's live provider is built around one dashboard operation that can be expanded over time. The current scaffold includes a request builder and typed response seam; production apps would continue by mapping the raw GraphQL response into `DashboardSnapshot`.

Useful GitHub GraphQL areas:

- `viewer.pullRequests`
- `viewer.repositories`
- `viewer.contributionsCollection`
- `search(type: ISSUE, query: "review-requested:@me")`
- `repository.pullRequest(number:)`

The app stores tokens in Keychain and keeps demo mode available for portfolio review.

