# Homepage Integration

Roastnode exposes `GET /api/v1/homepage/summary` for Homepage’s Custom API service widget. Send `Authorization: Bearer <token>` over HTTPS. Each token gives read-only access to the aggregate counts of one household. The household and reporting timezone come from the credential. The route accepts no query parameters and uses `Cache-Control: no-store`. Missing, invalid and revoked credentials receive HTTP 401. Browser sessions cannot authorize this endpoint.

| JSON field | Meaning |
| --- | --- |
| `brews.last_24h` | Brews recorded in the previous 24 elapsed hours |
| `brews.this_week` | Brews recorded since Monday at midnight in the integration timezone |
| `brews.this_month` | Brews recorded since the first of the month at midnight in the integration timezone |
| `brews.all_time` | All recorded brews in the household |
| `bags.open` | Bags in Roastnode’s open inventory scope |
| `bags.nearly_finished` | Open bags with an estimated zero to four brews remaining |

Brew counts use `occurred_at`. Nearly finished estimates divide the bag’s remaining grams by its average recorded Bean In and round down. Bags without usable Bean In history are omitted from the nearly finished count. Empty counts are returned as integer `0`.

## Issue and revoke credentials

Run the Rails tasks in the deployed web container, or in a shell configured for the intended Roastnode instance. Replace `42` with the household’s workspace ID. Choose a distinct name per integration and an explicit timezone such as `Europe/Berlin`.

```sh
bin/rails 'roastnode:homepage:issue[42,Santiago Homepage,Europe/Berlin]'
bin/rails 'roastnode:homepage:revoke[42,Santiago Homepage]'
```

Issuance prints the bearer token once. Save it in Ansible Vault or your dashboard’s secret store. Roastnode stores only the SHA-256 digest. For rotation, issue a credential with a new name, update the dashboard and verify it, then revoke the old credential. Deleting a household revokes all its credentials. Workspace exports and logical instance backup archives omit dashboard credentials. Issue fresh credentials after restoring to a new instance.

## Configure the service widget

Add a service under a group in `services.yaml`. Substitute the bearer header from your secret store when rendering the file. Restrict the rendered file to the Homepage service user and disable Ansible diff for the task that writes it. The Homepage server uses the bearer token, and its users can read the returned counts. Enable the card only on a dashboard whose audience is authorized to see the household’s counts. [Homepage Custom API documentation](https://gethomepage.dev/widgets/services/customapi/)

```yaml
- Roastnode:
    href: https://app.roastnode.de/
    widget:
      type: customapi
      url: https://app.roastnode.de/api/v1/homepage/summary
      headers:
        Authorization: "Bearer REPLACE_FROM_SECRET_STORE"
      refreshInterval: 60000
      mappings:
        - {field: brews.last_24h, label: Brews 24h, format: number}
        - {field: brews.this_week, label: Brews this week, format: number}
        - {field: bags.open, label: Open bags, format: number}
        - {field: bags.nearly_finished, label: Nearly finished, format: number}
```
