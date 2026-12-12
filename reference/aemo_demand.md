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
#> # Retrieved: 2026-12-12 16:34 UTC 
#> # Rows: 6  Cols: 127
#> 
#>        settlementdate runno regionid dispatchinterval intervention totaldemand
#> 1 2026-12-13 01:35:00     1     VIC1      20261212259            0     5141.74
#> 2 2026-12-13 01:40:00     1     VIC1      20261212260            0     5096.36
#> 3 2026-12-13 01:45:00     1     VIC1      20261212261            0     5074.93
#> 4 2026-12-13 01:50:00     1     VIC1      20261212262            0     5047.80
#> 5 2026-12-13 01:55:00     1     VIC1      20261212263            0     4958.18
#> 6 2026-12-13 02:00:00     1     VIC1      20261212264            0     4987.48
#>   availablegeneration availableload demandforecast dispatchablegeneration
#> 1            7992.174          2064            -15                4863.07
#> 2            7981.602          2064            -20                4824.03
#> 3            7980.043          2064            -15                4800.82
#> 4            7977.553          2064            -14                4731.04
#> 5            7976.101          2064            -13                4809.40
#> 6            7975.557          2064            -16                4584.36
#>   dispatchableload netinterchange excessgeneration lower5mindispatch
#> 1                3        -281.68                0              <NA>
#> 2                7        -279.33                0              <NA>
#> 3               21        -295.11                0              <NA>
#> 4                3        -319.76                0              <NA>
#> 5               15        -163.78                0              <NA>
#> 6               33        -436.12                0              <NA>
#>   lower5minimport lower5minlocaldispatch lower5minlocalprice lower5minlocalreq
#> 1            <NA>                 152.00                <NA>              <NA>
#> 2            <NA>                 142.00                <NA>              <NA>
#> 3            <NA>                  37.00                <NA>              <NA>
#> 4            <NA>                  27.00                <NA>              <NA>
#> 5            <NA>                  63.08                <NA>              <NA>
#> 6            <NA>                  33.00                <NA>              <NA>
#>   lower5minprice lower5minreq lower5minsupplyprice lower60secdispatch
#> 1           <NA>         <NA>                 <NA>               <NA>
#> 2           <NA>         <NA>                 <NA>               <NA>
#> 3           <NA>         <NA>                 <NA>               <NA>
#> 4           <NA>         <NA>                 <NA>               <NA>
#> 5           <NA>         <NA>                 <NA>               <NA>
#> 6           <NA>         <NA>                 <NA>               <NA>
#>   lower60secimport lower60seclocaldispatch lower60seclocalprice
#> 1             <NA>                   43.00                 <NA>
#> 2             <NA>                  126.38                 <NA>
#> 3             <NA>                  158.00                 <NA>
#> 4             <NA>                  159.00                 <NA>
#> 5             <NA>                  159.00                 <NA>
#> 6             <NA>                  141.73                 <NA>
#>   lower60seclocalreq lower60secprice lower60secreq lower60secsupplyprice
#> 1               <NA>            <NA>          <NA>                  <NA>
#> 2               <NA>            <NA>          <NA>                  <NA>
#> 3               <NA>            <NA>          <NA>                  <NA>
#> 4               <NA>            <NA>          <NA>                  <NA>
#> 5               <NA>            <NA>          <NA>                  <NA>
#> 6               <NA>            <NA>          <NA>                  <NA>
#>   lower6secdispatch lower6secimport lower6seclocaldispatch lower6seclocalprice
#> 1              <NA>            <NA>                  32.00                <NA>
#> 2              <NA>            <NA>                  32.00                <NA>
#> 3              <NA>            <NA>                  32.00                <NA>
#> 4              <NA>            <NA>                 121.15                <NA>
#> 5              <NA>            <NA>                  31.00                <NA>
#> 6              <NA>            <NA>                  38.00                <NA>
#>   lower6seclocalreq lower6secprice lower6secreq lower6secsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise5mindispatch raise5minimport raise5minlocaldispatch raise5minlocalprice
#> 1              <NA>            <NA>                  82.00                <NA>
#> 2              <NA>            <NA>                  81.00                <NA>
#> 3              <NA>            <NA>                 199.00                <NA>
#> 4              <NA>            <NA>                 178.49                <NA>
#> 5              <NA>            <NA>                 197.00                <NA>
#> 6              <NA>            <NA>                 144.91                <NA>
#>   raise5minlocalreq raise5minprice raise5minreq raise5minsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise60secdispatch raise60secimport raise60seclocaldispatch
#> 1               <NA>             <NA>                      71
#> 2               <NA>             <NA>                      71
#> 3               <NA>             <NA>                      71
#> 4               <NA>             <NA>                      71
#> 5               <NA>             <NA>                      80
#> 6               <NA>             <NA>                      80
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
#> 1                     53                <NA>              <NA>           <NA>
#> 2                     55                <NA>              <NA>           <NA>
#> 3                     47                <NA>              <NA>           <NA>
#> 4                     57                <NA>              <NA>           <NA>
#> 5                     66                <NA>              <NA>           <NA>
#> 6                     57                <NA>              <NA>           <NA>
#>   raise6secreq raise6secsupplyprice aggegatedispatcherror
#> 1         <NA>                 <NA>                  <NA>
#> 2         <NA>                 <NA>                  <NA>
#> 3         <NA>                 <NA>                  <NA>
#> 4         <NA>                 <NA>                  <NA>
#> 5         <NA>                 <NA>                  <NA>
#> 6         <NA>                 <NA>                  <NA>
#>   aggregatedispatcherror         lastchanged initialsupply clearedsupply
#> 1               17.63466 2026/12/13 01:30:03    5200.25883       5195.71
#> 2               15.81389 2026/12/13 01:35:03    5157.48602       5153.02
#> 3               16.32986 2026/12/13 01:40:02    5131.46152       5147.52
#> 4               14.23198 2026/12/13 01:45:02     5119.8768       5093.33
#> 5               15.00087 2026/12/13 01:50:02    5006.15227       5021.57
#> 6               15.04221 2026/12/13 01:55:01     5053.5736        5066.7
#>   lowerregimport lowerreglocaldispatch lowerreglocalreq lowerregreq
#> 1           <NA>                    15             <NA>        <NA>
#> 2           <NA>                    21             <NA>        <NA>
#> 3           <NA>                    15             <NA>        <NA>
#> 4           <NA>                    17             <NA>        <NA>
#> 5           <NA>                    15             <NA>        <NA>
#> 6           <NA>                    10             <NA>        <NA>
#>   raiseregimport raisereglocaldispatch raisereglocalreq raiseregreq
#> 1           <NA>                    64             <NA>        <NA>
#> 2           <NA>                    43             <NA>        <NA>
#> 3           <NA>                    63             <NA>        <NA>
#> 4           <NA>                    62             <NA>        <NA>
#> 5           <NA>                    61             <NA>        <NA>
#> 6           <NA>                    49             <NA>        <NA>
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
#> 1                        1038                         1016
#> 2                        1027                         1014
#> 3                        1023                         1013
#> 4                        1022                         1013
#> 5                        1040                         1023
#> 6                        1042                         1024
#>   raise5minactualavailability raiseregactualavailability
#> 1                        1012                   944.9640
#> 2                        1011                   979.7991
#> 3                        1011                   827.8000
#> 4                        1011                   877.5078
#> 5                        1021                   882.0000
#> 6                        1021                   967.9908
#>   lower6secactualavailability lower60secactualavailability
#> 1                         918                          959
#> 2                         918                          959
#> 3                         918                          959
#> 4                         917                          958
#> 5                         917                          958
#> 6                         910                          951
#>   lower5minactualavailability lowerregactualavailability lorsurplus lrcsurplus
#> 1                         969                   1613.598       <NA>       <NA>
#> 2                         969                   1580.293       <NA>       <NA>
#> 3                         969                   1603.450       <NA>       <NA>
#> 4                         968                   1554.494       <NA>       <NA>
#> 5                         968                   1560.650       <NA>       <NA>
#> 6                         961                   1507.765       <NA>       <NA>
#>   totalintermittentgeneration demand_and_nonschedgen     uigf
#> 1                      18.510               5214.220 58.17444
#> 2                      19.460               5172.480 51.60155
#> 3                      20.640               5168.160 50.04308
#> 4                      21.255               5114.585 45.55294
#> 5                      22.440               5044.010 38.10097
#> 6                      22.865               5089.565 36.55741
#>   semischedule_clearedmw semischedule_compliancemw ss_solar_uigf ss_wind_uigf
#> 1               58.17444                         0             0     58.17444
#> 2               51.60155                         0             0     51.60155
#> 3               50.04308                         0             0     50.04308
#> 4               45.55294                         0             0     45.55294
#> 5               38.10097                         0             0     38.10097
#> 6               36.55741                         0             0     36.55741
#>   ss_solar_clearedmw ss_wind_clearedmw ss_solar_compliancemw
#> 1                  0          58.17444                     0
#> 2                  0          51.60155                     0
#> 3                  0          50.04308                     0
#> 4                  0          45.55294                     0
#> 5                  0          38.10097                     0
#> 6                  0          36.55741                     0
#>   ss_wind_compliancemw wdr_initialmw wdr_available wdr_dispatched
#> 1                    0             0             0              0
#> 2                    0             0             0              0
#> 3                    0             0             0              0
#> 4                    0             0             0              0
#> 5                    0             0             0              0
#> 6                    0             0             0              0
#>   raise1seclocaldispatch lower1seclocaldispatch raise1secactualavailability
#> 1                     11                   1.00                         605
#> 2                      7                   1.00                         597
#> 3                    121                   1.19                         597
#> 4                      7                   1.00                         596
#> 5                     13                   1.00                         604
#> 6                     12                   1.00                         603
#>   lower1secactualavailability ss_solar_availability ss_wind_availability
#> 1                         674                     0             58.17444
#> 2                         674                     0             51.60155
#> 3                         674                     0             50.04308
#> 4                         674                     0             45.55294
#> 5                         674                     0             38.10097
#> 6                         667                     0             36.55741
#>   bdu_energy_storage bdu_min_avail bdu_max_avail bdu_clearedmw_gen
#> 1        1259.074880          2064          1041         65.835060
#> 2        1254.874840          2064          1037                27
#> 3        1248.427830          2064          1037                75
#> 4          1242.4289          2064          1039                19
#> 5        1239.169360          2064          1047                15
#> 6        1238.845750          2064          1048                 1
#>   bdu_clearedmw_load bdu_initial_energy_storage demand_mw
#> 1                  3                1263.958470   5141.74
#> 2                  7                1259.326720   5096.36
#> 3                 21                1253.640620   5074.93
#> 4                  3                  1247.1364   5047.80
#> 5                 15                  1241.0187   4958.18
#> 6                 33                1238.516290   4987.48
options(op)
# }
```
