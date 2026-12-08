*** |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
*** |  authors, and contributors see CITATION.cff file. This file is part
*** |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
*** |  AGPL-3.0, you are granted additional permissions described in the
*** |  MAgPIE License Exception, version 1.0 (see LICENSE file).
*** |  Contact: magpie@pik-potsdam.de

* ==================
* Land conservation
* ==================

* Define natural vegetation conservation options based on
* remaining natural vegation in current time step

* Include all remaining primary forest areas in IFL conservation target
p22_add_consv(t,j,"IFL","primforest") = pcm_land(j,"primforest") * p22_conservation_fader(t);
p22_add_consv(t,j,"BH_IFL","primforest") = pcm_land(j,"primforest") * p22_conservation_fader(t);


if(m_year(t) <= sm_fix_SSP2,
* from 1995 to 2020 land conservation is based on
* historic trends as derived from WDPA
 p22_conservation_area(t,j,land) = sum(cell(i,j),
      p22_wdpa_baseline(t,j,"%c22_base_protect%",land) * p22_country_weight(i)
      + p22_wdpa_baseline(t,j,"%c22_base_protect_noselect%",land) * (1-p22_country_weight(i))
      );

else

** Future land conservation
p22_conservation_area(t,j,land) = sum(cell(i,j),
      p22_wdpa_baseline(t,j,"%c22_base_protect%",land) * p22_country_weight(i)
      + p22_wdpa_baseline(t,j,"%c22_base_protect_noselect%",land) * (1-p22_country_weight(i))
      );
p22_wdpa_secdforest(t,j) = p22_conservation_area(t,j,"secdforest");
* future options for land conservation are added to the WDPA baseline
p22_conservation_area(t,j,land_consv) =
    sum(cell(i,j),
      p22_wdpa_baseline(t,j,"%c22_base_protect%",land_consv) * p22_country_weight(i)
      + p22_wdpa_baseline(t,j,"%c22_base_protect_noselect%",land_consv) * (1-p22_country_weight(i))
      )
    + sum(cell(i,j),
      p22_add_consv(t,j,"%c22_protect_scenario%",land_consv) * p22_country_weight(i)
      + p22_add_consv(t,j,"%c22_protect_scenario_noselect%",land_consv) * (1-p22_country_weight(i))
      );
);

* -----------------------
* Protect remaining land
* -----------------------

* Note: The prescribed conservation area for each land pool can be smaller, equal or 
* higher than the land pools of the previous time step. If the conservation area is 
* larger and s22_restore_land = 1, missing land will be restored.
pm_land_conservation(t,j,land,"protect") = p22_conservation_area(t,j,land);
pm_land_conservation(t,j,land,"protect")$(pm_land_conservation(t,j,land,"protect") > pcm_land(j,land)) = pcm_land(j,land);


* -------------------
* Land restoration
* -------------------

if(s22_restore_land = 1 OR m_year(t) <= sm_fix_SSP2,

** Calculate restoration targets
* Grassland
pm_land_conservation(t,j,"past","restore")$(p22_conservation_area(t,j,"past") > pcm_land(j,"past")) =
        p22_conservation_area(t,j,"past") - pcm_land(j,"past");
* Forest land
* Total forest restoration requirements are attributed to
* secdforest, as primforest cannot be restored by definition
pm_land_conservation(t,j,"secdforest","restore") =
        (p22_conservation_area(t,j,"primforest") + p22_conservation_area(t,j,"secdforest"))
        - (pcm_land(j,"primforest") + pcm_land(j,"secdforest"));
pm_land_conservation(t,j,"secdforest","restore")$(pm_land_conservation(t,j,"secdforest","restore") < 1e-6) = 0;
* Other land
pm_land_conservation(t,j,"other","restore")$(p22_conservation_area(t,j,"other") > pcm_land(j,"other")) =
        p22_conservation_area(t,j,"other") - pcm_land(j,"other");

* Adjust forest, grassland and other land restoration depending on given land available for restoration (restoration potential)

* Secondary forest restoration is limited by secondary forest restoration potential
p22_secdforest_restore_pot(t,j) = sum(land, pcm_land(j, land))
                - pcm_land(j, "urban")
                - sum(land_timber, pcm_land(j, land_timber))
                - pm_land_conservation(t,j,"past","protect")
                - vm_land.lo(j,"crop")
                - vm_treecover.l(j);
p22_secdforest_restore_pot(t,j)$(p22_secdforest_restore_pot(t,j) < 1e-6) = 0;
pm_land_conservation(t,j,"secdforest","restore")$(pm_land_conservation(t,j,"secdforest","restore") > p22_secdforest_restore_pot(t,j)) = p22_secdforest_restore_pot(t,j);

* Grassland restoration is limited by grassland restoration potential
p22_past_restore_pot(t,j) = sum(land, pcm_land(j, land))
              - pcm_land(j, "urban")
              - sum(land_timber, pcm_land(j, land_timber))
              - pm_land_conservation(t,j,"past","protect")
              - pm_land_conservation(t,j,"secdforest","restore")
              - vm_land.lo(j,"crop")
              - vm_treecover.l(j);
p22_past_restore_pot(t,j)$(p22_past_restore_pot(t,j) < 1e-6) = 0;
pm_land_conservation(t,j,"past","restore")$(pm_land_conservation(t,j,"past","restore") > p22_past_restore_pot(t,j)) = p22_past_restore_pot(t,j);

* Other land restoration is limited by other land restoration potential
p22_other_restore_pot(t,j) = sum(land, pcm_land(j, land))
               - pcm_land(j, "urban")
               - sum(land_timber, pcm_land(j, land_timber))
               - sum(consv_type, pm_land_conservation(t,j,"past",consv_type))
               - pm_land_conservation(t,j,"secdforest","restore")
               - vm_land.lo(j,"crop")
               - vm_treecover.l(j);
p22_other_restore_pot(t,j)$(p22_other_restore_pot(t,j) < 1e-6) = 0;
pm_land_conservation(t,j,"other","restore")$(pm_land_conservation(t,j,"other","restore") > p22_other_restore_pot(t,j)) = p22_other_restore_pot(t,j);

else

* set restoration to zero
pm_land_conservation(t,j,land,"restore") = 0;

);

* -------------------
* Reconversion
* -------------------
p22_reconv(t,j) = 0;
if(s22_reconversion = 1 AND m_year(t) > sm_fix_SSP2,
* Reconverted other land that matured to secondary forest is tracked as secondary forest, at most the
* maturation measured in postsolve
p22_other_prev(j) = pcm_land(j,"other");
p22_reconv_mature(j) = min(p22_reconv_done(j,"other"), p22_mature_avl(j),
        max(0, pm_land_conservation(t,j,"other","protect") + p22_reconv_done(j,"other") - pcm_land(j,"other")));
p22_mature_avl(j) = p22_mature_avl(j) - p22_reconv_mature(j);
p22_reconv_done(j,"other") = p22_reconv_done(j,"other") - p22_reconv_mature(j);
p22_reconv_done(j,"secdforest") = p22_reconv_done(j,"secdforest") + p22_reconv_mature(j);
* Reconverted land stays natural
pm_land_conservation(t,j,land_reconv22,"protect") =
        min(pcm_land(j,land_reconv22), pm_land_conservation(t,j,land_reconv22,"protect") + p22_reconv_done(j,land_reconv22));
* Land available per pool: agricultural land, unprotected secondary forest, and secondary forest
* protected only by the conservation layer
p22_reconv_cap(j,"ag") = max(0, pcm_land(j,"crop") - vm_land.lo(j,"crop") - vm_treecover.l(j)
        + pcm_land(j,"past") - pm_land_conservation(t,j,"past","protect"));
p22_reconv_cap(j,"forest") = max(0, pcm_land(j,"secdforest") - pm_land_conservation(t,j,"secdforest","protect"));
p22_reconv_cap(j,"forest_consv") = max(0, pm_land_conservation(t,j,"secdforest","protect")
        - min(pcm_land(j,"secdforest"), p22_wdpa_secdforest(t,j) + p22_reconv_done(j,"secdforest")));
* Target still due incl. moved targets; for agricultural land, land already reconverted counts
p22_reconv_due(j,reconv_pool22) = i22_reconv_target(t,j,reconv_pool22) - p22_reconv_moved(j,reconv_pool22)
        + p22_reconv_add(j,reconv_pool22);
p22_reconv_due(j,"ag") = p22_reconv_due(j,"ag") - sum(land_reconv22, p22_reconv_done(j,land_reconv22));
p22_reconv_gap(i,reconv_pool22) = sum(cell(i,j), max(0, p22_reconv_due(j,reconv_pool22) - p22_reconv_cap(j,reconv_pool22)));
p22_reconv_spare(j,reconv_pool22) = max(0, p22_reconv_cap(j,reconv_pool22) - p22_reconv_due(j,reconv_pool22));
p22_reconv_spare_reg(i,reconv_pool22) = sum(cell(i,j), p22_reconv_spare(j,reconv_pool22));
* Targets above the available land of a cluster move to clusters of the same region and no longer count
* for the cluster they came from; conservation-layer targets add no protection and do not move
p22_reconv_add(j,reconv_move22) = p22_reconv_add(j,reconv_move22) + p22_reconv_spare(j,reconv_move22)
        * sum(cell(i,j)$(p22_reconv_spare_reg(i,reconv_move22) > 0),
          min(1, p22_reconv_gap(i,reconv_move22) / p22_reconv_spare_reg(i,reconv_move22)));
p22_reconv_moved(j,reconv_move22) = p22_reconv_moved(j,reconv_move22)
        + max(0, p22_reconv_due(j,reconv_move22) - p22_reconv_cap(j,reconv_move22))
        * sum(cell(i,j)$(p22_reconv_gap(i,reconv_move22) > 0),
          min(1, p22_reconv_spare_reg(i,reconv_move22) / p22_reconv_gap(i,reconv_move22)));
p22_reconv_ag(t,j) = max(0, i22_reconv_target(t,j,"ag") - p22_reconv_moved(j,"ag") + p22_reconv_add(j,"ag"));
p22_reconv(t,j) = min(p22_reconv_cap(j,"ag"), p22_reconv_ag(t,j) - sum(land_reconv22, p22_reconv_done(j,land_reconv22)));
p22_reconv(t,j)$(p22_reconv(t,j) < 1e-6) = 0;
* Regional forest targets not met; the pool D remainder counts against conservation-layer forest left in the region
p22_reconv_shortfall(t,i,"forest") = max(0, p22_reconv_gap(i,"forest") - p22_reconv_spare_reg(i,"forest")
        - max(0, p22_reconv_spare_reg(i,"forest_consv") - p22_reconv_gap(i,"forest_consv")));
p22_reconv_shortfall(t,i,"forest_consv") = max(0, p22_reconv_gap(i,"forest_consv") - p22_reconv_spare_reg(i,"forest_consv"));
* Managed forest is reconverted by protecting secondary forest, which excludes it from harvest
p22_reconv_forest(t,j) = - pm_land_conservation(t,j,"secdforest","protect");
pm_land_conservation(t,j,"secdforest","protect") = min(pcm_land(j,"secdforest"),
        pm_land_conservation(t,j,"secdforest","protect") + i22_reconv_target(t,j,"forest") - p22_reconv_moved(j,"forest")
        + p22_reconv_add(j,"forest"));
p22_reconv_forest(t,j) = p22_reconv_forest(t,j) + pm_land_conservation(t,j,"secdforest","protect")
        + min(p22_reconv_cap(j,"forest_consv"), i22_reconv_target(t,j,"forest_consv"))
        + p22_reconv_spare(j,"forest_consv") * sum(cell(i,j)$(p22_reconv_spare_reg(i,"forest_consv") > 0), min(1,
          (p22_reconv_gap(i,"forest_consv") + max(0, p22_reconv_gap(i,"forest") - p22_reconv_spare_reg(i,"forest")))
          / p22_reconv_spare_reg(i,"forest_consv")));
);

if (m_year(t) >= s22_base_protect_reversal,
  pm_land_conservation(t,j,land,consv_type) = 0;
);


