# UX403 Exercise 14: Create Charts in Object Pages

## Objective

A List Report shows **products**. Its Object Page gets a **column chart** with the total gross amount of the product's sales, grouped by customer.

This needs two CDS views: one for the product list and one for the chart data, linked by an association. A `#CHART_REFERENCE` facet on the product view points to the chart annotation of the data view.

**State of this repository: chart working, deploy prepared (04.12.2026).** Backend objects are active in the company sandbox and pushed with abapGit. The Fiori Elements app is generated, and the Object Page shows the column chart with company names against the live service. The deployment as BSP `ZUX403_CHART` is configured (step 11). See [Status](#status).

---

## Relation to `fiorielements-sadl`

Exercises 05 to 13 were done in the repository `fiorielements-sadl`, on one evolving sales order example (`SEPM_I_SalesOrder`). Exercise 14 uses a **different data source** (`SEPM_I_Product`, `SEPM_I_SalesOrderItem`), so it starts a new repository. From Exercise 14 on, **each exercise has its own repository**, with its own ABAP package and its own app.

The new repository is **independent**: no shared Git history, no submodule, no shared ABAP package. Useful conventions were **copied** (see [Conventions carried over](#conventions-carried-over)).

---

## System landscape

```text
 IDES (reached only via Remote Desktop)            Mac
 ┌───────────────────────────────────┐   ┌──────────────────────────────────┐
 │ ADT: CDS views, metadata ext.     │   │ VS Code + Claude Code            │
 │ /IWFND/MAINT_SERVICE              │   │ fiorielements-FE/ (UI5 app)      │
 │ abapGit ── push/pull ──┐          │   │ mock data only                   │
 └────────────────────────┼──────────┘   └───────────────┬──────────────────┘
                          ▼                              │ git push/pull
                ┌─────────────────── GitHub ─────────────▼───┐
                │  src/ (abapGit)        fiorielements-FE/   │
                └────────────────────────────────────────────┘
```

- **The SAP system is the source of truth for `src/`.** Objects are created in ADT and serialized by abapGit. Never edit `src/` by hand.
- **Git is the source of truth for everything else** (`README.md`, `.abapgit.xml`, `fiorielements-FE/`).
- The Mac cannot reach IDES. The app is therefore built from **metadata snapshots** exported from IDES and runs with **mock data**. A live test against IDES is an open point.
- This README is the channel into the Remote Desktop session: open it on GitHub there and copy the source below into ADT.
- **Office setup (from 04.12.2026):** the office Windows PC reaches the **company sandbox** directly. The backend objects were created there, and the app was generated and tested against it. No Remote Desktop session or snapshot transfer is needed in this setup.

---

## Names

`##` from the course is replaced by `00`, as in `fiorielements-sadl`.

| Item | Name | Note |
|---|---|---|
| ABAP package | `ZCODE_GIT_UX403_EX14_CHART` | linked to this repository with abapGit |
| CDS view (products) | `ZCDS_UX403_CHART_00` | SQL view `ZCDSUX403CH00`, `@OData.publish: true` |
| CDS view (chart data) | `ZCDS_UX403_CHART_D_00` | SQL view `ZCDSUX403CD00` |
| Metadata extensions | `ZCDS_UX403_CHART_00_UI`, `ZCDS_UX403_CHART_D_00_UI` | all `@UI.*` annotations |
| OData service | `ZCDS_UX403_CHART_00_CDS` | generated on activation |
| Fiori Elements app | folder `fiorielements-FE/`, app ID `ztrainchart.productchart` | namespace `ztrainchart`, module `productchart` |

---

## Before Scaffolding

Information that must be known **before** the objects and the app are created.

### In IDES (via Remote Desktop)

- [ ] **EPM demo data exists.** Data Preview (F8) on `SEPM_I_Product` and `SEPM_I_SalesOrderItem` returns rows. If not, generate the EPM data (transaction `SEPM_DG`).
- [ ] **Names are free.** No `ZCDS_UX403_CHART_00`, `ZCDS_UX403_CHART_D_00` or package `ZCODE_GIT_UX403_EX14_CHART` exists yet.
- [ ] **abapGit reaches GitHub** (it did for `fiorielements-sadl`).
- [ ] **SAPUI5 version** of IDES, e.g. from `/sap/public/bc/ui5_ui5/1/resources/sap-ui-version.json` in the browser. It sets the app's `minUI5Version`, because IDES is the only possible deploy target.
- [ ] **Gateway system alias** for the service registration (same as for `ZCDS_UX403_SADL_00_CDS`).
- [ ] **Field names in `SEPM_I_Product`** for *Main Category* and *Category* (see step 4). The course template `Template1` is not available outside the course system.

### On the Mac

- [ ] **Node.js 22.13 or newer** in the app folder (`@sap/ux-specification` needs it). The app folder gets an `.nvmrc`.
- [ ] **Fiori MCP and UI5 MCP servers** registered for this folder (local scope is per folder).
- [ ] **File transfer** from the Remote Desktop session to the Mac (folder redirection or clipboard) for two metadata files (step 9).

---

## Pieces Needed

| Layer | Piece | Where |
|---|---|---|
| Backend | Chart data view with `@DefaultAggregation: #SUM` | IDES → `src/` |
| Backend | Product view with association `_Sales` and `@OData.publish: true` | IDES → `src/` |
| Backend | Metadata extension with `@UI.chart` (data view) | IDES → `src/` |
| Backend | Metadata extension with header, list and facets incl. `#CHART_REFERENCE` (product view) | IDES → `src/` |
| Backend | OData service `ZCDS_UX403_CHART_00_CDS`, registered as **local object** | IDES only (not in Git) |
| Front end | Metadata snapshot (`$metadata`) and annotation document (`…_VAN`), cleaned | `fiorielements-FE/webapp/localService/` |
| Front end | Fiori Elements V2 List Report / Object Page app, mock mode | `fiorielements-FE/` |

---

## Training Deviation

| Official exercise | This repository |
|---|---|
| Course system, SAP BTP trial and SAP Business Application Studio | Backend in IDES (via Remote Desktop), front end on the Mac (VS Code, Fiori MCP server) |
| UI annotations directly in the CDS views | `@UI.*` in two metadata extensions (convention since Ex06). `@DefaultAggregation`, `@OData.publish` and the association stay in the views. |
| Source from template files on the course drive | `Template2` (data view) taken from the course screenshot; `Template1` (product view) rebuilt from `SEPM_I_Product` |
| Service registered in the course package | Registered as **local object**, so system-specific objects stay out of this public repository |
| App generated in SAP Business Application Studio via a destination | App generated with the SAP Fiori application generator in VS Code on a Windows PC, connected directly to the company sandbox (no destination, credentials not stored) |

---

# Implementation Steps

## 1. Prepare IDES

1. Complete the checklist [Before Scaffolding](#before-scaffolding).
2. Create the package `ZCODE_GIT_UX403_EX14_CHART`, of the same type as the package of `fiorielements-sadl` in IDES. Use a neutral description, without a branch name.
3. In abapGit: **New Online** → URL of this repository, branch `main`, package `ZCODE_GIT_UX403_EX14_CHART`.

## 2. Chart data view `ZCDS_UX403_CHART_D_00`

Create it **first**: it is the target of the association in step 4.

```abap
@AbapCatalog.sqlViewName: 'ZCDSUX403CD00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 add chart in object page - data'
@Metadata.allowExtensions: true

define view ZCDS_UX403_CHART_D_00
  as select from SEPM_I_SalesOrderItem
{
  key _SalesOrder.SalesOrder,
  key SalesOrderItem,
  key _Product.Product,
  key _SalesOrder._Customer.CompanyName,

      @DefaultAggregation: #SUM
      GrossAmountInTransacCurrency as GrossAmount
}
```

- Same source as the course screenshot, without `@UI.chart`, plus `@Metadata.allowExtensions: true`.
- `@DefaultAggregation: #SUM` is a data annotation and stays in the view. It makes the entity set an aggregated one, which the chart needs.
- `#CHECK` without an access control only gives a warning in ADT.

Activate (Ctrl+F3) and check the Data Preview (F8).

## 3. Metadata extension `ZCDS_UX403_CHART_D_00_UI`

```abap
@Metadata.layer: #CORE
@UI.chart: [ { title:       'Gross Amount By Customer',
               description: 'Gross Amount By Customer',
               chartType:   #COLUMN,
               dimensions:  [ 'CompanyName' ],
               measures:    [ 'GrossAmount' ] } ]
annotate view ZCDS_UX403_CHART_D_00 with
{
  @UI.lineItem: [ { position: 10 } ]
  CompanyName;

  @UI.lineItem: [ { position: 20 } ]
  GrossAmount;
}
```

- The dimension is `CompanyName`, the element name in the view (see [Course Errata](#course-errata)).
- The two line items are not needed for the chart. They keep the element list non-empty and give a table view if the entity is ever shown as a list.
- **If ADT rejects `@UI.chart` in the metadata extension:** put it back in the view (above `define view`) and record that here.

## 4. Product view `ZCDS_UX403_CHART_00`

```abap
@AbapCatalog.sqlViewName: 'ZCDSUX403CH00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 add chart in object page'
@Metadata.allowExtensions: true
@OData.publish: true

define view ZCDS_UX403_CHART_00
  as select from SEPM_I_Product
  association [*] to ZCDS_UX403_CHART_D_00 as _Sales
    on $projection.Product = _Sales.Product
{
  key Product,

      // add Main Category and Category here (see note)

      ProductType,

      _Sales
}
```

**Note: field list.** The course Object Page shows *Product ID*, *Main Category*, *Category* and *Type Code*. Only `Product` and `ProductType` are confirmed (association condition and course screenshot). Find the other two with code completion (Ctrl+Space) on `SEPM_I_Product`, and record the names here. Unverified candidates: `ProductCategory`, and `MainProductCategory` via the category association.

Activate. Activation generates the service `ZCDS_UX403_CHART_00_CDS`. ADT may mark `@OData.publish` with a warning that the service is not active yet; that is expected until step 6.

## 5. Metadata extension `ZCDS_UX403_CHART_00_UI`

```abap
@Metadata.layer: #CORE
@UI.headerInfo: { typeName:       'Product',
                  typeNamePlural: 'Products',
                  title:          { type: #STANDARD, value: 'Product' } }
annotate view ZCDS_UX403_CHART_00 with
{
  @UI.facet: [ { label:    'General Information',
                 id:       'COLLFAC1',
                 type:     #COLLECTION,
                 position: 10 },
               { parentId: 'COLLFAC1',
                 type:     #IDENTIFICATION_REFERENCE,
                 position: 10 },
               { label:         'Chart',
                 type:          #CHART_REFERENCE,
                 targetElement: '_Sales',
                 position:      20 } ]
  @UI.lineItem:       [ { position: 10, importance: #HIGH } ]
  @UI.identification: [ { position: 10 } ]
  @UI.selectionField: [ { position: 10 } ]
  Product;

  @UI.lineItem:       [ { position: 40 } ]
  @UI.identification: [ { position: 40 } ]
  ProductType;
}
```

Positions 20 and 30 are left free for *Main Category* and *Category*. Add them here with `@UI.lineItem` and `@UI.identification` once they are in the view.

## 6. Register the OData service as a local object

1. `/IWFND/MAINT_SERVICE` → **Add Service** → system alias from the checklist → search `ZCDS_UX403_CHART_00_CDS`.
2. In the package assignment, choose **Local Object** (`$TMP`).

Reason: registration creates system-specific objects (ICF node, service group, authorization defaults). In `fiorielements-sadl` they ended up in the abapGit package, and the generated ICF node name begins with a system ID and client. This repository is public, and the registration has to be done once per system anyway.

## 7. Verify the service (browser in the Remote Desktop session)

- `$metadata` of `/sap/opu/odata/sap/ZCDS_UX403_CHART_00_CDS/` contains the entity sets `ZCDS_UX403_CHART_00` and `ZCDS_UX403_CHART_D_00`, and a navigation property `to_Sales`.
- The chart data entity type is marked as aggregated (`sap:semantics="aggregate"`), with `GrossAmount` as measure. This is expected from `@DefaultAggregation`; **check it**.
- The annotation document `ZCDS_UX403_CHART_00_CDS_VAN` contains `UI.Chart` for the chart data entity and a `UI.ReferenceFacet` with target `to_Sales/@UI.Chart`.
- If the old state is returned, clear the caches (`/IWFND/CACHE_CLEANUP`, `/IWBEP/CACHE_CLEANUP`).

## 8. Push the backend with abapGit

Stage and commit, e.g. `Ex14: product and sales chart views`, then push to `main`.

Expected in the staging list: the package, two DDLS, two DDLX, and the generated service objects (`IWSV`, `IWMO`, `IWVB`). **Not expected:** `SICF`, `IWSG`, `SUSH` (and possibly `IWOM`). If they appear, the registration went into the package; move those objects to `$TMP` before pushing.

Commits made on the Mac only change files outside `src/`. They do not require a pull in abapGit before the next push.

## 9. Export metadata snapshots for the front end

In the browser of the Remote Desktop session, save:

| URL | Save as |
|---|---|
| `/sap/opu/odata/sap/ZCDS_UX403_CHART_00_CDS/$metadata` | `metadata.xml` |
| `/sap/opu/odata/IWFND/CATALOGSERVICE;v=2/Annotations(TechnicalName='ZCDS_UX403_CHART_00_CDS_VAN',Version='0001')/$value/` | `ZCDS_UX403_CHART_00_CDS_VAN.xml` |

Transfer both files to the Mac, **into a folder outside the repository**. Before they are committed, absolute host URLs are replaced by relative `/sap/...` paths, and no host, client or system ID may remain.

## 10. Scaffold the Fiori Elements app

**Done on 04.12.2026** with the SAP Fiori application generator 1.34.0 in VS Code (Windows office PC), connected directly to the company sandbox. Credentials were not stored.

| Generator step | Value |
|---|---|
| Template | List Report Page (OData V2) |
| Data source | Connect to a System → new ABAP On-Premise system (URL + client) |
| Service / main entity | `ZCDS_UX403_CHART_00_CDS` / `ZCDS_UX403_CHART_00`, no navigation entity |
| Table columns | not added automatically (they come from `@UI.lineItem`); responsive table |
| Module / namespace | `productchart` / `ztrainchart` → app ID `ztrainchart.productchart` |
| SAPUI5 version | 1.136.23 (as the sandbox) |
| Deployment / FLP config | not added |

After generation:

- Folder `productchart/` renamed to `fiorielements-FE/`.
- Host and client replaced by placeholders in `ui5.yaml`, `ui5-mock.yaml`, `ui5-local.yaml`; absolute service URLs in `.appGenInfo.json` and the app `README.md` made relative. Real values only in the untracked `ui5.personal.yaml` (start with `npm run start-personal`).
- The generator also writes `.vscode/launch.json` in the repository root with the real client; `.vscode/` is ignored.
- `manifest.json` migrated to version 2 (as in `fiorielements-sadl`); `sap.chart` and `sap.viz` added to `ui5-local.yaml`; `.nvmrc` (`22`) added for the Mac.
- The generator already includes the annotation document `ZCDS_UX403_CHART_00_CDS_VAN` as a second data source, and creates no local LROP annotations.
- Checks: `run_manifest_validation` valid, `run_ui5_linter` 0 findings.

**Test (live, sandbox):** Go → products → Object Page shows *General Information* and the column chart *Gross Amount By Customer* with company names.

**Test (mock):** `npm run start-mock` shows the product list; the chart stays empty, because the generated mock data has no link between products and sales.

**Later change (via Fiori MCP server):** `dataLoadSettings.loadDataOnAppLaunch: "always"` on the List Report, so the products load without **Go**. It applies to the *Standard* variant only; a user default variant without *Apply Automatically* overrides it.

## 11. Deploy to the company sandbox

| Item | Value |
|---|---|
| BSP application | `ZUX403_CHART` → `/sap/bc/ui5_ui5/sap/zux403_chart/` |
| Package | `$ZCODE_UX403_UI` (local, **not** the abapGit package, otherwise abapGit would serialize the BSP into `src/`); no transport |
| Config | `ui5-deploy.yaml` (tracked, placeholders); real host and client in the untracked `ui5-deploy.personal.yaml` |

1. If it doesn't exist yet: create the package `$ZCODE_UX403_UI` in ADT (local package, no transport layer).
2. Create `ui5-deploy.personal.yaml` if missing: copy `ui5-deploy.yaml` and fill in host and client.
3. In `fiorielements-FE/`: `npm run deploy-test` (test mode: nothing is written), check the summary, then `npm run deploy`. Both ask for the SAP user and password.
4. Test `/sap/bc/ui5_ui5/sap/zux403_chart/index.html` in the sandbox. A launchpad tile is a separate, optional step.

`npm run undeploy` removes the BSP again.

## Continue on another computer

- **Git** has everything except personal values: clone or `git pull`, then `npm ci` in `fiorielements-FE/` (Node ≥ 22.13, see `.nvmrc`).
- **Recreate the untracked files:** `ui5.personal.yaml` and `ui5-deploy.personal.yaml` (copy the tracked file, fill in host and client). `.vscode/launch.json` is optional.
- **Mock preview** works everywhere: `npm run start-mock`. Live preview and deploy need a network route to the sandbox (office network).

---

## Conventions Carried Over

| From `fiorielements-sadl` | Here |
|---|---|
| SAP system is the source of truth for `src/`; never edit it by hand | same |
| `.abapgit.xml`: starting folder `/src/`, folder logic `PREFIX`, language `E` | copied, name changed |
| `*.pdf` and OS files ignored | same `.gitignore` |
| Front end in `fiorielements-FE/`, maintained with plain Git | same folder name |
| Placeholders in `ui5*.yaml`, real values in `*.personal.yaml` | same, plus a root rule |
| `@UI.*` in metadata extensions, data annotations in the view | same |
| README as status record (objective, deviation, steps, lessons, status) | same structure |
| Commit messages prefixed with the exercise, e.g. `Ex14: …` | same |
| No system IDs, clients, user or host names in Git | same, and service registration kept out of the package |
| Claude Code files (`CLAUDE.md`, `.claude/`, `.mcp.json`) local only | same, protected by local Git hooks |

Not carried over: the branch-per-exercise chain. One exercise per repository, so `main` is enough.

---

## Open Assumptions

- **Live test against IDES.** Not needed for the exercise any more (validated in the company sandbox). From the Mac, IDES is still reachable only via Remote Desktop. A deploy package must never be the abapGit package.
- **Chart in mock mode.** Confirmed empty (see step 10). Hand-written mock data for `ZCDS_UX403_CHART_D_00` could fill it; not done.
- **Product field list.** *Main Category* and *Category* are not in the view yet; the Object Page shows *Product* and *Type Code* only.
- **`@UI.chart` in a metadata extension:** ✅ confirmed working in the company sandbox.
- **Two backends.** abapGit links this repository to one package per system. If IDES is linked as well, only one system should push to `main`; the other only pulls.
- **App experience.** OData V2 List Report / Object Page, as in the course. `@OData.publish` produces OData V2; OData V4 would need a RAP service binding and is out of scope.
- **Later exercises** with other data sources (e.g. `SEPM_I_Stock`, `SEPM_P_SalesOrderItemCube`) get their own repositories.

---

## Course Errata

- Task 4, step 3 names `CustomerName` as the dimension. The table and the screenshot use `CompanyName`, which is the element name in the data view.
- The result screenshot shows a single bar labelled *No value* on the company axis. In the company sandbox the company names appear correctly.

---

## Status

**Chart working (04.12.2026)**

- ✅ repository created; conventions, `.abapgit.xml` and `.gitignore` copied
- ✅ Claude Code files protected by local Git hooks
- ✅ backend source prepared (steps 2–5)
- ✅ backend objects created and activated (company sandbox)
- ✅ service registered as local object: no `SICF`/`IWSG` in `src/`; one `SUSH` file (authorization defaults, no system data)
- ✅ backend pushed with abapGit
- ✅ Fiori Elements app generated, cleaned and validated (step 10)
- ✅ chart validated against the live service
- ✅ list loads on app launch (Fiori MCP server)
- ✅ deploy configuration prepared (step 11): BSP `ZUX403_CHART`, package `$ZCODE_UX403_UI`
- [ ] deployed and tested in the sandbox (step 11)
- [ ] *Main Category* and *Category* added to the product view
- [ ] optional: more app improvements with the Fiori MCP server (chart variant management, tab layout, Excel export)

---

## Lessons Learned

- **On a desktop PC the Fiori generator connects directly to an ABAP system** (URL + client). A destination is only needed in SAP Business Application Studio.
- **The generator writes system details into several files:** `ui5*.yaml`, `.appGenInfo.json`, the app `README.md` and `.vscode/launch.json`. Check all of them before the first commit; the metadata snapshots themselves contained no host.
- **`@UI.chart` works in a metadata extension.** The `#CHART_REFERENCE` facet becomes `UI.ReferenceFacet` with target `to_Sales/@UI.Chart`; `@DefaultAggregation: #SUM` makes the data entity `sap:semantics="aggregate"`.
- **The chart shows company names**, unlike the course screenshot (*No value*).
- **The generated mock data does not follow associations**, so an Object Page chart stays empty in mock mode.

---

## Source

Exercise content based on *UX403, Unit 5, Solution 14: Create Charts in Object Pages*. The course material is not part of this repository.
