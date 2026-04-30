@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'WBS PRPS'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_WBS_PRPS
  as select from prps
    inner join proj on proj.pspnr = prps.psphi
{
  // ── WBS Element: Keys ──────────────────────────────────────────
  prps.pspnr          as WbsInternalId,         // Internal WBS element number (PS_POSNR)
  prps.posid          as WbsExternalId,          // WBS element external ID (PS_POSID)
  prps.post1          as WbsDescription,         // WBS element short description

  // ── Project Definition: Keys ───────────────────────────────────
  proj.pspnr          as ProjectInternalId,      // Internal project number (PS_INTNR)
  proj.pspid          as ProjectExternalId,      // Project external ID (PS_PSPID)
  proj.post1          as ProjectDescription,     // Project short description

  // ── Organisational Assignment ──────────────────────────────────
  proj.vkokr          as ControllingArea,        // Controlling area (PS_VKOKR)
  proj.vbukr          as ProjectCompanyCode,     // Company code of project (PS_VBUKR)
  prps.pbukr          as WbsCompanyCode,         // Company code of WBS element (PS_PBUKR)
  proj.vgsbr          as ProjectBusinessArea,    // Business area of project (PS_VGSBR)
  prps.pgsbr          as WbsBusinessArea,        // Business area of WBS element (PS_PGSBR)
  proj.prctr          as ProjectProfitCenter,    // Profit center of project
  prps.prctr          as WbsProfitCenter,        // Profit center of WBS element
  prps.pkokr          as WbsControllingArea,     // Controlling area of WBS element (PS_PKOKR)

  // ── Responsible Persons ────────────────────────────────────────
  proj.vernr          as ProjectManager,         // Project manager personnel number (PS_VERNR)
  proj.verna          as ProjectManagerName,     // Project manager name (PS_VERNA)
  prps.vernr          as WbsManager,             // WBS element manager personnel number
  prps.verna          as WbsManagerName,         // WBS element manager name

  // ── Scheduling ─────────────────────────────────────────────────
  proj.plfaz          as ProjectPlannedStart,    // Planned project start date (PS_PLFAZ_CHG)
  proj.plsez          as ProjectPlannedFinish,   // Planned project finish date (PS_PLSEZ_CHG)

  // ── WBS Hierarchy & Control ────────────────────────────────────
  prps.psphi          as TopWbsInternalId,       // Top-level WBS / project reference (PS_PSPHI)
  prps.stufe          as HierarchyLevel,         // WBS hierarchy level (PS_STUFE)
  prps.poski          as WbsPosition,            // Position in WBS hierarchy (PS_POSKI)
  prps.prart          as ProjectType,            // Project type (PS_PRART)
  prps.plakz          as PlanningElement,        // Planning element indicator (PS_PLAKZ)
  prps.belkz          as AccountAssignmentElement,// Account assignment element indicator (PS_BELKZ)
  prps.fakkz          as BillingElement,         // Billing element indicator (PS_FAKKZ)

  // ── Cost Center Assignment ─────────────────────────────────────
  prps.fkokr          as ResponsibleCCArea,      // Controlling area of responsible CC (PS_FKOKR)
  prps.fkstl          as ResponsibleCostCenter,  // Responsible cost center (PS_FKSTL)
  prps.akokr          as RequestingCCArea,       // Controlling area of requesting CC (PS_AKOKR)
  prps.akstl          as RequestingCostCenter,   // Requesting cost center (PS_AKSTL)

  // ── Plant & Location ───────────────────────────────────────────
  proj.werks          as ProjectPlant,           // Plant of project (WERKS_D)
  prps.werks          as WbsPlant,               // Plant of WBS element (WERKS_D)

  // ── Currencies ────────────────────────────────────────────────
  proj.pwhie          as ProjectCurrency,        // Project currency (PS_PWHIE)
  prps.pwpos          as WbsElementCurrency,     // WBS element currency (PS_PWPOS)

  // ── Administrative Fields ──────────────────────────────────────
  proj.ernam          as ProjectCreatedBy,       // Created by (ERNAM)
  proj.erdat          as ProjectCreatedOn,       // Created on (ERDAT)
  proj.aenam          as ProjectChangedBy,       // Last changed by (AENAM)
  proj.aedat          as ProjectChangedOn,       // Last changed on (UPDAT)
  prps.ernam          as WbsCreatedBy,           // WBS created by (ERNAM)
  prps.erdat          as WbsCreatedOn,           // WBS created on (ERDAT)
  prps.aenam          as WbsChangedBy,           // WBS last changed by (AENAM)
  prps.aedat          as WbsChangedOn,           // WBS last changed on (UPDAT)

  // ── Status & Deletion ──────────────────────────────────────────
  proj.loevm          as ProjectDeletionFlag,    // Deletion flag project (LOEVM)
  prps.loevm          as WbsDeletionFlag         // Deletion flag WBS element (LOEVM)
}
