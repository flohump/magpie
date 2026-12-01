*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

sets

  base22 All baseline protection options
    / none, WDPA, WDPA_I-II-III, WDPA_IV-V-VI /

  wdpa_cat22(base22) Protected area categories
    / WDPA, WDPA_I-II-III, WDPA_IV-V-VI /

  consv22_all All conservation options
  / none, 30by30, KBA, GSN_DSA, GSN_RarePhen, GSN_AreaIntct, GSN_ClimTier1, GSN_ClimTier2,
    BH, IFL, BH_IFL, IrrC_50pc, IrrC_75pc, IrrC_95pc, IrrC_99pc, IrrC_75pc_30by30,
    IrrC_95pc_30by30, IrrC_99pc_30by30, IrrC_100pc, CCA, GSN_HalfEarth, PBL_HalfEarth,
    LandMark_IPLC_delineated, LandMark_IPLC_indicative, LandMark_IPLC_all, BTC2 /

  consv_prio22(consv22_all) Conservation priority areas
  / 30by30, KBA, GSN_DSA, GSN_RarePhen, GSN_AreaIntct, GSN_ClimTier1, GSN_ClimTier2,
    BH, IFL, BH_IFL, IrrC_50pc, IrrC_75pc, IrrC_95pc, IrrC_99pc, IrrC_75pc_30by30,
    IrrC_95pc_30by30, IrrC_99pc_30by30, IrrC_100pc, CCA, GSN_HalfEarth, PBL_HalfEarth,
    LandMark_IPLC_delineated, LandMark_IPLC_indicative, LandMark_IPLC_all, BTC2 /

  consv_type Type of land conservation
  / protect, restore /

  reconv_pool22 Land pools with reconversion targets
  / ag, forest, forest_consv /

  reconv_move22(reconv_pool22) Pools whose targets move between clusters of a region
  / ag, forest /

  reconv_stage22 Milestones of reconversion targets
  / m1, m2 /

  land_reconv22(land) Natural land receiving reconverted agricultural land
  / secdforest, other /

;

alias(land_reconv22,land_reconv22_2);
