# Regional electricity demand

Returns 5-minute regional demand from `DISPATCHREGIONSUM`. Three demand
measures are supported, aligned with AEMO's Demand Terms taxonomy:

## Usage

``` r
aemo_demand(
  region,
  start,
  end,
  measure = c("operational", "operational_less_snsg", "native"),
  intervention = FALSE
)
```

## Source

AEMO NEMweb, AEMO Copyright Permissions Notice.

## Arguments

- region:

  NEM region code. Vector accepted.

- start, end:

  Window (inclusive), character or POSIXct.

- measure:

  One of `"operational"` (default), `"operational_less_snsg"`, or
  `"native"`.

- intervention:

  Logical. Default `FALSE` filters to market pricing runs.

## Value

An `aemo_tbl` with columns `settlementdate`, `regionid`, `demand_mw`
(the requested measure), plus the underlying DISPATCHREGIONSUM columns
used in the derivation.

## Details

- `"operational"` (default): `TOTALDEMAND`, the grid-measured demand met
  by scheduled and semi-scheduled generation plus net interchange. This
  is the quantity AEMO dispatches.

- `"operational_less_snsg"`: `TOTALDEMAND` minus small non-scheduled
  generation (SS_SOLAR_UIGF + SS_WIND_UIGF where present).

- `"native"`: `TOTALDEMAND` plus estimated rooftop PV generation.
  Closest to end-use consumption. If the rooftop PV component is not
  available in DISPATCHREGIONSUM the function warns and returns
  `TOTALDEMAND`; users should join with
  [`aemo_rooftop_pv()`](https://charlescoverdale.github.io/aemo/reference/aemo_rooftop_pv.md)
  for a full native-demand estimate.

Timestamps are AEST (UTC+10, no DST).

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  d <- aemo_demand("VIC1", now - 3600, now)
  head(d)
})
#> # aemo_tbl: AEMO demand VIC1 (operational)
#> # Source:   https://nemweb.com.au
#> # Licence:  AEMO Copyright Permissions Notice
#> # Retrieved: 2026-12-02 20:22 UTC 
#> # Rows: 6  Cols: 127
#> 
#>        settlementdate runno regionid dispatchinterval intervention totaldemand
#> 1 2026-12-03 05:25:00     1     VIC1      20261203017            0     5091.61
#> 2 2026-12-03 05:30:00     1     VIC1      20261203018            0     5174.17
#> 3 2026-12-03 05:35:00     1     VIC1      20261203019            0     5160.45
#> 4 2026-12-03 05:40:00     1     VIC1      20261203020            0     5249.41
#> 5 2026-12-03 05:45:00     1     VIC1      20261203021            0     5257.37
#> 6 2026-12-03 05:50:00     1     VIC1      20261203022            0     5216.26
#>   availablegeneration availableload demandforecast dispatchablegeneration
#> 1            7642.224          1874             23                5011.22
#> 2            7660.731          1874             21                4995.62
#> 3            7756.360          1874             21                4912.36
#> 4            7744.352          1874             27                4930.98
#> 5            7807.498          1874             32                5011.50
#> 6            7906.005          1874             33                5123.52
#>   dispatchableload netinterchange excessgeneration lower5mindispatch
#> 1                0         -80.39                0              <NA>
#> 2                0        -178.55                0              <NA>
#> 3                0        -248.09                0              <NA>
#> 4                0        -318.43                0              <NA>
#> 5                0        -245.87                0              <NA>
#> 6                0         -92.74                0              <NA>
#>   lower5minimport lower5minlocaldispatch lower5minlocalprice lower5minlocalreq
#> 1            <NA>                     21                <NA>              <NA>
#> 2            <NA>                     41                <NA>              <NA>
#> 3            <NA>                     41                <NA>              <NA>
#> 4            <NA>                     37                <NA>              <NA>
#> 5            <NA>                     19                <NA>              <NA>
#> 6            <NA>                     22                <NA>              <NA>
#>   lower5minprice lower5minreq lower5minsupplyprice lower60secdispatch
#> 1           <NA>         <NA>                 <NA>               <NA>
#> 2           <NA>         <NA>                 <NA>               <NA>
#> 3           <NA>         <NA>                 <NA>               <NA>
#> 4           <NA>         <NA>                 <NA>               <NA>
#> 5           <NA>         <NA>                 <NA>               <NA>
#> 6           <NA>         <NA>                 <NA>               <NA>
#>   lower60secimport lower60seclocaldispatch lower60seclocalprice
#> 1             <NA>                      34                 <NA>
#> 2             <NA>                      52                 <NA>
#> 3             <NA>                      53                 <NA>
#> 4             <NA>                      42                 <NA>
#> 5             <NA>                      26                 <NA>
#> 6             <NA>                      26                 <NA>
#>   lower60seclocalreq lower60secprice lower60secreq lower60secsupplyprice
#> 1               <NA>            <NA>          <NA>                  <NA>
#> 2               <NA>            <NA>          <NA>                  <NA>
#> 3               <NA>            <NA>          <NA>                  <NA>
#> 4               <NA>            <NA>          <NA>                  <NA>
#> 5               <NA>            <NA>          <NA>                  <NA>
#> 6               <NA>            <NA>          <NA>                  <NA>
#>   lower6secdispatch lower6secimport lower6seclocaldispatch lower6seclocalprice
#> 1              <NA>            <NA>                  31.00                <NA>
#> 2              <NA>            <NA>                  49.00                <NA>
#> 3              <NA>            <NA>                  49.38                <NA>
#> 4              <NA>            <NA>                  36.00                <NA>
#> 5              <NA>            <NA>                  21.00                <NA>
#> 6              <NA>            <NA>                  15.00                <NA>
#>   lower6seclocalreq lower6secprice lower6secreq lower6secsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise5mindispatch raise5minimport raise5minlocaldispatch raise5minlocalprice
#> 1              <NA>            <NA>                  92.00                <NA>
#> 2              <NA>            <NA>                  92.00                <NA>
#> 3              <NA>            <NA>                  66.00                <NA>
#> 4              <NA>            <NA>                  78.00                <NA>
#> 5              <NA>            <NA>                  78.00                <NA>
#> 6              <NA>            <NA>                  75.22                <NA>
#>   raise5minlocalreq raise5minprice raise5minreq raise5minsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise60secdispatch raise60secimport raise60seclocaldispatch
#> 1               <NA>             <NA>                      69
#> 2               <NA>             <NA>                      73
#> 3               <NA>             <NA>                      77
#> 4               <NA>             <NA>                      73
#> 5               <NA>             <NA>                      71
#> 6               <NA>             <NA>                      69
#>   raise60seclocalprice raise60seclocalreq raise60secprice raise60secreq
#> 1                 <NA>               <NA>            <NA>          <NA>
#> 2                 <NA>               <NA>            <NA>          <NA>
#> 3                 <NA>               <NA>            <NA>          <NA>
#> 4                 <NA>               <NA>            <NA>          <NA>
#> 5                 <NA>               <NA>            <NA>          <NA>
#> 6                 <NA>               <NA>            <NA>          <NA>
#>   raise60secsupplyprice raise6secdispatch raise6secimport
#> 1                  <NA>              <NA>            <NA>
#> 2                  <NA>              <NA>            <NA>
#> 3                  <NA>              <NA>            <NA>
#> 4                  <NA>              <NA>            <NA>
#> 5                  <NA>              <NA>            <NA>
#> 6                  <NA>              <NA>            <NA>
#>   raise6seclocaldispatch raise6seclocalprice raise6seclocalreq raise6secprice
#> 1                     47                <NA>              <NA>           <NA>
#> 2                     45                <NA>              <NA>           <NA>
#> 3                     48                <NA>              <NA>           <NA>
#> 4                     48                <NA>              <NA>           <NA>
#> 5                     50                <NA>              <NA>           <NA>
#> 6                     46                <NA>              <NA>           <NA>
#>   raise6secreq raise6secsupplyprice aggegatedispatcherror
#> 1         <NA>                 <NA>                  <NA>
#> 2         <NA>                 <NA>                  <NA>
#> 3         <NA>                 <NA>                  <NA>
#> 4         <NA>                 <NA>                  <NA>
#> 5         <NA>                 <NA>                  <NA>
#> 6         <NA>                 <NA>                  <NA>
#>   aggregatedispatcherror         lastchanged initialsupply clearedsupply
#> 1               -1.45649 2026/12/03 05:20:02    5115.09982       5137.14
#> 2               -2.51098 2026/12/03 05:25:03    5200.90467       5212.57
#> 3                1.70843 2026/12/03 05:30:02    5176.33322       5205.06
#> 4                5.24901 2026/12/03 05:35:02    5263.95367       5300.17
#> 5                6.24621 2026/12/03 05:40:01    5269.31717       5309.28
#> 6                7.48032 2026/12/03 05:45:02    5230.57088        5249.2
#>   lowerregimport lowerreglocaldispatch lowerreglocalreq lowerregreq
#> 1           <NA>                    25             <NA>        <NA>
#> 2           <NA>                    30             <NA>        <NA>
#> 3           <NA>                    15             <NA>        <NA>
#> 4           <NA>                    25             <NA>        <NA>
#> 5           <NA>                    20             <NA>        <NA>
#> 6           <NA>                    15             <NA>        <NA>
#>   raiseregimport raisereglocaldispatch raisereglocalreq raiseregreq
#> 1           <NA>                    54             <NA>        <NA>
#> 2           <NA>                    50             <NA>        <NA>
#> 3           <NA>                   107             <NA>        <NA>
#> 4           <NA>                    91             <NA>        <NA>
#> 5           <NA>                    47             <NA>        <NA>
#> 6           <NA>                    57             <NA>        <NA>
#>   raise5minlocalviolation raisereglocalviolation raise60seclocalviolation
#> 1                    <NA>                   <NA>                     <NA>
#> 2                    <NA>                   <NA>                     <NA>
#> 3                    <NA>                   <NA>                     <NA>
#> 4                    <NA>                   <NA>                     <NA>
#> 5                    <NA>                   <NA>                     <NA>
#> 6                    <NA>                   <NA>                     <NA>
#>   raise6seclocalviolation lower5minlocalviolation lowerreglocalviolation
#> 1                    <NA>                    <NA>                   <NA>
#> 2                    <NA>                    <NA>                   <NA>
#> 3                    <NA>                    <NA>                   <NA>
#> 4                    <NA>                    <NA>                   <NA>
#> 5                    <NA>                    <NA>                   <NA>
#> 6                    <NA>                    <NA>                   <NA>
#>   lower60seclocalviolation lower6seclocalviolation raise5minviolation
#> 1                     <NA>                    <NA>               <NA>
#> 2                     <NA>                    <NA>               <NA>
#> 3                     <NA>                    <NA>               <NA>
#> 4                     <NA>                    <NA>               <NA>
#> 5                     <NA>                    <NA>               <NA>
#> 6                     <NA>                    <NA>               <NA>
#>   raiseregviolation raise60secviolation raise6secviolation lower5minviolation
#> 1              <NA>                <NA>               <NA>               <NA>
#> 2              <NA>                <NA>               <NA>               <NA>
#> 3              <NA>                <NA>               <NA>               <NA>
#> 4              <NA>                <NA>               <NA>               <NA>
#> 5              <NA>                <NA>               <NA>               <NA>
#> 6              <NA>                <NA>               <NA>               <NA>
#>   lowerregviolation lower60secviolation lower6secviolation
#> 1              <NA>                <NA>               <NA>
#> 2              <NA>                <NA>               <NA>
#> 3              <NA>                <NA>               <NA>
#> 4              <NA>                <NA>               <NA>
#> 5              <NA>                <NA>               <NA>
#> 6              <NA>                <NA>               <NA>
#>   raise6secactualavailability raise60secactualavailability
#> 1                         912                          913
#> 2                         984                          950
#> 3                         928                          924
#> 4                         944                          906
#> 5                         907                          869
#> 6                         939                          891
#>   raise5minactualavailability raiseregactualavailability
#> 1                         905                        422
#> 2                         920                        458
#> 3                         924                        483
#> 4                         903                        455
#> 5                         867                        442
#> 6                         869                        433
#>   lower6secactualavailability lower60secactualavailability
#> 1                         549                          570
#> 2                         573                          594
#> 3                         767                          788
#> 4                         581                          602
#> 5                         739                          760
#> 6                         653                          674
#>   lower5minactualavailability lowerregactualavailability lorsurplus lrcsurplus
#> 1                         580                   1271.894       <NA>       <NA>
#> 2                         604                   1067.750       <NA>       <NA>
#> 3                         798                   1451.194       <NA>       <NA>
#> 4                         612                   1214.750       <NA>       <NA>
#> 5                         770                   1464.750       <NA>       <NA>
#> 6                         684                   1281.750       <NA>       <NA>
#>   totalintermittentgeneration demand_and_nonschedgen      uigf
#> 1                    104.1767               5241.317 328.22394
#> 2                    106.7873               5319.357 401.73134
#> 3                    110.0754               5315.135 472.35978
#> 4                    116.7202               5416.890 500.35192
#> 5                    121.1459               5430.426 565.49836
#> 6                    122.3483               5371.548 673.00516
#>   semischedule_clearedmw semischedule_compliancemw ss_solar_uigf ss_wind_uigf
#> 1               328.2239                      0.00      35.38741    292.83653
#> 2               401.6233                      2.22      82.27024     319.4611
#> 3               472.3598                      0.00     134.54877    337.81101
#> 4               499.9829                      4.12     170.75379    329.59813
#> 5               565.4984                      0.00     232.91497    332.58339
#> 6               672.5232                      6.52     341.58206     331.4231
#>   ss_solar_clearedmw ss_wind_clearedmw ss_solar_compliancemw
#> 1           35.38741          292.8365                  0.00
#> 2           82.16224          319.4611                  2.22
#> 3          134.54877          337.8110                  0.00
#> 4          170.38479          329.5981                  4.12
#> 5          232.91497          332.5834                  0.00
#> 6          341.10006          331.4231                  6.52
#>   ss_wind_compliancemw wdr_initialmw wdr_available wdr_dispatched
#> 1                    0             0             0              0
#> 2                    0             0             0              0
#> 3                    0             0             0              0
#> 4                    0             0             0              0
#> 5                    0             0             0              0
#> 6                    0             0             0              0
#>   raise1seclocaldispatch lower1seclocaldispatch raise1secactualavailability
#> 1                  12.44                      0                         439
#> 2                  20.00                      0                         493
#> 3                  14.00                      0                         451
#> 4                  20.00                      0                         451
#> 5                   8.88                      0                         413
#> 6                  18.00                      0                         446
#>   lower1secactualavailability ss_solar_availability ss_wind_availability
#> 1                         443              35.38741             292.8365
#> 2                         382              82.27024             319.4611
#> 3                         556             134.54877             337.8110
#> 4                         490             170.75379             329.5981
#> 5                         543             232.91497             332.5834
#> 6                         477             341.58206             331.4231
#>   bdu_energy_storage bdu_min_avail bdu_max_avail bdu_clearedmw_gen
#> 1        1032.369440          1874           587               122
#> 2          1028.1879          1874           532                28
#> 3        1026.423210          1874           557                29
#> 4          1021.1573          1874           522                25
#> 5        1018.012450          1874           523                40
#> 6        1014.497750          1874           514                45
#>   bdu_clearedmw_load bdu_initial_energy_storage demand_mw
#> 1                  0                1042.820710   5091.61
#> 2                  0                1035.046160   5174.17
#> 3                  0                1029.841240   5160.45
#> 4                  0                1025.724570   5249.41
#> 5                  0                1021.876090   5257.37
#> 6                  0                  1018.2119   5216.26
options(op)
# }
```
