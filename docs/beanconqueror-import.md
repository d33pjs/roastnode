# Beanconqueror Import

Beanconqueror Import brings the first practical subset of a Beanconqueror JSON export into the active Roastnode workspace.

## Importing a Coffee by Link

Use **Beans → Import a bean link** to paste a Beanconqueror roaster QR URL, such as `https://beanconqueror.com/?qr=b752c21b`. Roastnode reads the eight-character code and queries Beanconqueror's fixed HTTPS roaster API. No Beanconqueror installation or account is needed. The request sends only the roaster code and does not follow redirects or load attachments. User-generated Beanconqueror share links and full JSON exports use different formats. The full-export workflow is described below.

The preview is the normal editable new-bean form. It creates a stock bag in the active workspace only when a workspace writer saves it. The roaster's listed price lacks a currency, so the purchase price can be entered manually. Importing the same coffee again lets the user add another bag and choose whether to link its coffee history.

Roasters can open `/bean-import-link/new` on a reachable Roastnode instance without signing in. The form generates an **Add to Roastnode** link for a product page or bag label. A link contains only the public product fields entered for it, using a bounded, versioned payload. It does not depend on a saved source bean, publication record, or workspace. A recipient can open the link on the instance that generated it, or paste it into their own instance without contacting the original host. Both paths require workspace write access to preview and save a bag.

## Included Now

- Owner/admin upload screen for Beanconqueror JSON exports.
- `DataImport` batch report with status, summary, warnings, and raw payload.
- Per-record source metadata for imported beans, equipment, preparation tools, and brews.
- Idempotent repeat imports by Beanconqueror `config.uuid`.
- Beans from `BEANS`.
- Grinders from `MILL`.
- Espresso-compatible preparation methods from `PREPARATION` as machine equipment.
- Nested preparation `tools` as Roastnode preparation tools.
- Espresso-compatible brews from `BREWS`. Quick Drip brew import is deferred.
- Brew inventory adjustments through the normal brew creation path.

## Mapping Notes

Beanconqueror records use `config.uuid` as stable source identity. Brew records link to beans, mills, preparation methods, and preparation tools by UUID.

Important mappings:

- `BEANS.name` -> bean name
- `BEANS.roaster` -> roaster name
- `BEANS.roastingDate` -> roast date
- `BEANS.buyDate` -> buy date
- `BEANS.weight` -> bag size
- `BEANS.cost` -> cost
- `BEANS.url` -> Purchase Website (`purchase_url`). Beanconqueror does not populate Coffee Origin Website.
- `BEANS.aromatics` -> flavor profile
- `BEANS.roast_type` / `roastType` -> roast type
- `BEANS.roast_degree` / `roastDegree` / `degreeOfRoast` -> degree of roast
- `BEANS.blend_type` / `blendType` -> blend type
- `BEANS.decaffeinated` / `decaf` -> decaf flag
- first `BEANS.bean_information` country, region, farm, farmer, elevation, variety, processing, harvested/crop date, and percentage -> variety information
- `BREWS.bean_weight_in`, falling back to `grind_weight` -> bean weight
- `BREWS.grind_weight` -> ground weight and dose
- `BREWS.brew_beverage_quantity`, falling back to `brew_quantity` -> beverage yield
- `BREWS.brew_time` -> total time
- `BREWS.coffee_first_drip_time` -> first drip
- `BREWS.coffee_blooming_time` -> pre-infusion

Imported preparation methods enable the machine pre-infusion option because Beanconqueror blooming time maps to that field. Low-flow-start and flow-control settings are not inferred from imported source data.

Unsupported or invalid records are skipped with warnings instead of failing the whole import.

## Deferred

- ZIP/media import.
- Background job processing.
- Quick Drip import and other non-espresso method templates.
- Settings, waters, green beans, graph data, device data, pressure profiles, and advanced Beanconqueror-specific fields.
- Fuzzy duplicate merge UI.
- Full Beanconqueror round-trip compatibility.

## Agent Notes

- Keep imports scoped to `current_workspace`.
- Preserve raw source data in `DataImport#raw_payload` and per-record `raw_import_data`.
- Do not automatically merge similar beans or brews.
- Do not import media bytes until the media archive design exists.
