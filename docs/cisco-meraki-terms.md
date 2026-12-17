# Cisco's terms, and how Fos.Meraki follows them

Fos.Meraki is a client for the Cisco Meraki Dashboard API. It is made by Foste IT ApS, not by Cisco. This page sums up
what Cisco's terms ask of it and of you, with links to the terms themselves. It isn't legal advice: the terms are what
count.

## Using the API

The Dashboard API's documentation says its use is governed by Cisco's
[Baseline API Terms](https://www.cisco.com/c/dam/en_us/about/doing_business/legal/supplemental-terms/Baseline-API-Terms.pdf),
the Acceptable Use Policy, the Meraki Offer Description and the Cisco General Terms
([the API's introduction](https://developer.cisco.com/meraki/api-v1/introduction/)). They apply to you when you use
Fos.Meraki, as they would with any other client:

- **API keys** are yours and your organization's. Keep them out of scripts, repositories and logs:
  `Connect-FosMeraki -ApiKey $env:MERAKI_DASHBOARD_API_KEY`, not a key in the script.
- **Rate limits.** Cisco limits each organization's calls (10 a second at the time of writing) and answers more with
  `429 Too Many Requests`. A list follows every page; stop early with `Select-Object -First`.
- **Writes change real networks.** Fos.Meraki's writes have been tested against a fake API only.

## Building and distributing Fos.Meraki

The Baseline API Terms license the API "for the sole purpose of developing, implementing, and distributing
integrations, applications, or services that work" with Cisco's offers. Fos.Meraki is such an integration. What it does
for the rest:

| The terms | Fos.Meraki |
|---|---|
| The API and its documentation are Cisco's, and aren't to be redistributed. | Cisco's OpenAPI description isn't in this repository or in any package: each build downloads it from [github.com/meraki/openapi](https://github.com/meraki/openapi). The help text copies each operation's and parameter's description from it, so that `Get-Help` explains what Cisco's documentation does; [THIRD-PARTY-NOTICES.txt](../THIRD-PARTY-NOTICES.txt), in every module and package, says that text is Cisco's and not covered by Fos.Meraki's MIT license. |
| No claim to be a Cisco partner, or certified or endorsed by Cisco. | The description, the README and the notices say Fos.Meraki is not affiliated with, endorsed or certified by Cisco. |
| Credentials not embedded in open-source projects. | There are none: the live smoke test reads its key from `$env:MERAKI_DASHBOARD_API_KEY`. |
| Cisco's trademarks used only in line with its trademark guidelines. | "Meraki" names the API the module is for. No Cisco logo or icon is used. Cisco, Cisco Meraki and Meraki are trademarks of Cisco Systems, Inc. |

Cisco's own SDKs (for example [dashboard-api-python](https://github.com/meraki/dashboard-api-python), MIT) are also
generated from the same description and carry its summaries in their documentation.
