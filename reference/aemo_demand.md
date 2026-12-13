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
#> ℹ Downloading <https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_…
#> ✔ Downloading <https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_…
#> 
#> # aemo_tbl: AEMO demand VIC1 (operational)
#> # Source:   https://nemweb.com.au
#> # Licence:  AEMO Copyright Permissions Notice
#> # Retrieved: 2026-12-13 12:27 UTC 
#> # Rows: 6  Cols: 127
#> 
#>        settlementdate runno regionid dispatchinterval intervention totaldemand
#> 1 2026-12-13 21:30:00     1     VIC1      20261213210            0     5660.10
#> 2 2026-12-13 21:35:00     1     VIC1      20261213211            0     5599.52
#> 3 2026-12-13 21:40:00     1     VIC1      20261213212            0     5524.44
#> 4 2026-12-13 21:45:00     1     VIC1      20261213213            0     5543.36
#> 5 2026-12-13 21:50:00     1     VIC1      20261213214            0     5505.50
#> 6 2026-12-13 21:55:00     1     VIC1      20261213215            0     5471.50
#>   availablegeneration availableload demandforecast dispatchablegeneration
#> 1           10351.796          2069            -34                6451.30
#> 2           10213.418          2069            -33                6320.67
#> 3           10181.172          1829            -35                6282.42
#> 4           10073.842          1829            -38                6131.84
#> 5           10027.843          1829            -37                6075.84
#> 6            9969.073          1829            -34                6093.07
#>   dispatchableload netinterchange excessgeneration lower5mindispatch
#> 1                0         791.19                0              <NA>
#> 2                0         721.15                0              <NA>
#> 3                0         757.98                0              <NA>
#> 4                0         588.48                0              <NA>
#> 5                0         570.35                0              <NA>
#> 6                0         621.57                0              <NA>
#>   lower5minimport lower5minlocaldispatch lower5minlocalprice lower5minlocalreq
#> 1            <NA>                     20                <NA>              <NA>
#> 2            <NA>                    131                <NA>              <NA>
#> 3            <NA>                     19                <NA>              <NA>
#> 4            <NA>                    122                <NA>              <NA>
#> 5            <NA>                     16                <NA>              <NA>
#> 6            <NA>                     13                <NA>              <NA>
#>   lower5minprice lower5minreq lower5minsupplyprice lower60secdispatch
#> 1           <NA>         <NA>                 <NA>               <NA>
#> 2           <NA>         <NA>                 <NA>               <NA>
#> 3           <NA>         <NA>                 <NA>               <NA>
#> 4           <NA>         <NA>                 <NA>               <NA>
#> 5           <NA>         <NA>                 <NA>               <NA>
#> 6           <NA>         <NA>                 <NA>               <NA>
#>   lower60secimport lower60seclocaldispatch lower60seclocalprice
#> 1             <NA>                   34.00                 <NA>
#> 2             <NA>                   34.00                 <NA>
#> 3             <NA>                   30.00                 <NA>
#> 4             <NA>                   83.25                 <NA>
#> 5             <NA>                  122.33                 <NA>
#> 6             <NA>                   32.00                 <NA>
#>   lower60seclocalreq lower60secprice lower60secreq lower60secsupplyprice
#> 1               <NA>            <NA>          <NA>                  <NA>
#> 2               <NA>            <NA>          <NA>                  <NA>
#> 3               <NA>            <NA>          <NA>                  <NA>
#> 4               <NA>            <NA>          <NA>                  <NA>
#> 5               <NA>            <NA>          <NA>                  <NA>
#> 6               <NA>            <NA>          <NA>                  <NA>
#>   lower6secdispatch lower6secimport lower6seclocaldispatch lower6seclocalprice
#> 1              <NA>            <NA>                  25.00                <NA>
#> 2              <NA>            <NA>                  22.00                <NA>
#> 3              <NA>            <NA>                  18.00                <NA>
#> 4              <NA>            <NA>                  47.68                <NA>
#> 5              <NA>            <NA>                  17.00                <NA>
#> 6              <NA>            <NA>                  22.38                <NA>
#>   lower6seclocalreq lower6secprice lower6secreq lower6secsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise5mindispatch raise5minimport raise5minlocaldispatch raise5minlocalprice
#> 1              <NA>            <NA>                  92.75                <NA>
#> 2              <NA>            <NA>                  91.34                <NA>
#> 3              <NA>            <NA>                  67.00                <NA>
#> 4              <NA>            <NA>                  90.00                <NA>
#> 5              <NA>            <NA>                  87.00                <NA>
#> 6              <NA>            <NA>                  89.00                <NA>
#>   raise5minlocalreq raise5minprice raise5minreq raise5minsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise60secdispatch raise60secimport raise60seclocaldispatch
#> 1               <NA>             <NA>                      76
#> 2               <NA>             <NA>                      65
#> 3               <NA>             <NA>                      66
#> 4               <NA>             <NA>                      66
#> 5               <NA>             <NA>                      58
#> 6               <NA>             <NA>                      62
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
#> 1                     48                <NA>              <NA>           <NA>
#> 2                     39                <NA>              <NA>           <NA>
#> 3                     38                <NA>              <NA>           <NA>
#> 4                     50                <NA>              <NA>           <NA>
#> 5                     36                <NA>              <NA>           <NA>
#> 6                     32                <NA>              <NA>           <NA>
#>   raise6secreq raise6secsupplyprice aggegatedispatcherror
#> 1         <NA>                 <NA>                  <NA>
#> 2         <NA>                 <NA>                  <NA>
#> 3         <NA>                 <NA>                  <NA>
#> 4         <NA>                 <NA>                  <NA>
#> 5         <NA>                 <NA>                  <NA>
#> 6         <NA>                 <NA>                  <NA>
#>   aggregatedispatcherror         lastchanged initialsupply clearedsupply
#> 1               34.18278 2026/12/13 21:25:01    5802.75095       5795.83
#> 2               38.37111 2026/12/13 21:30:03    5731.12947       5727.29
#> 3                0.00000 2026/12/13 21:35:03    5700.34854       5661.15
#> 4               36.33187 2026/12/13 21:40:02     5679.8977       5677.08
#> 5               39.91356 2026/12/13 21:45:03    5645.12832       5631.77
#> 6               42.77579 2026/12/13 21:50:02    5592.63602       5605.88
#>   lowerregimport lowerreglocaldispatch lowerreglocalreq lowerregreq
#> 1           <NA>                    26             <NA>        <NA>
#> 2           <NA>                    15             <NA>        <NA>
#> 3           <NA>                    15             <NA>        <NA>
#> 4           <NA>                    10             <NA>        <NA>
#> 5           <NA>                    15             <NA>        <NA>
#> 6           <NA>                    15             <NA>        <NA>
#>   raiseregimport raisereglocaldispatch raisereglocalreq raiseregreq
#> 1           <NA>                100.00             <NA>        <NA>
#> 2           <NA>                 50.00             <NA>        <NA>
#> 3           <NA>                 50.00             <NA>        <NA>
#> 4           <NA>                117.00             <NA>        <NA>
#> 5           <NA>                 50.01             <NA>        <NA>
#> 6           <NA>                119.00             <NA>        <NA>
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
#> 1                   1041.0000                    1043.0000
#> 2                    999.0009                    1001.0009
#> 3                   1001.0000                    1002.0000
#> 4                    971.0009                     973.0009
#> 5                   1000.0009                    1002.0009
#> 6                    973.0009                     976.0009
#>   raise5minactualavailability raiseregactualavailability
#> 1                   1042.0000                      964.9
#> 2                   1001.0009                      898.9
#> 3                   1002.0000                      910.0
#> 4                    973.0009                      914.0
#> 5                   1002.0009                      937.0
#> 6                    974.0009                      859.0
#>   lower6secactualavailability lower60secactualavailability
#> 1                         794                          835
#> 2                         908                          949
#> 3                         790                          831
#> 4                         804                          825
#> 5                         903                          944
#> 6                         904                          945
#>   lower5minactualavailability lowerregactualavailability lorsurplus lrcsurplus
#> 1                         844                   1571.550       <NA>       <NA>
#> 2                         958                   1938.548       <NA>       <NA>
#> 3                         840                   1630.650       <NA>       <NA>
#> 4                         834                   1838.805       <NA>       <NA>
#> 5                         954                   1923.315       <NA>       <NA>
#> 6                         954                   2089.115       <NA>       <NA>
#>   totalintermittentgeneration demand_and_nonschedgen       uigf
#> 1                    146.6196               5942.450 1315.79556
#> 2                    144.5870               5871.877 1175.41812
#> 3                    140.7320               5801.882 1149.17206
#> 4                    124.4888               5801.569 1041.84247
#> 5                    114.4408               5746.211  995.84289
#> 6                    107.5011               5713.381  937.07349
#>   semischedule_clearedmw semischedule_compliancemw ss_solar_uigf ss_wind_uigf
#> 1              1315.7956                         0             0   1315.79556
#> 2              1175.4181                         0             0   1175.41812
#> 3              1149.1721                         0             0   1149.17206
#> 4              1041.8425                         0             0   1041.84247
#> 5               995.8429                         0             0    995.84289
#> 6               937.0735                         0             0    937.07349
#>   ss_solar_clearedmw ss_wind_clearedmw ss_solar_compliancemw
#> 1                  0         1315.7956                     0
#> 2                  0         1175.4181                     0
#> 3                  0         1149.1721                     0
#> 4                  0         1041.8425                     0
#> 5                  0          995.8429                     0
#> 6                  0          937.0735                     0
#>   ss_wind_compliancemw wdr_initialmw wdr_available wdr_dispatched
#> 1                    0             0             0              0
#> 2                    0             0             0              0
#> 3                    0             0             0              0
#> 4                    0             0             0              0
#> 5                    0             0             0              0
#> 6                    0             0             0              0
#>   raise1seclocaldispatch lower1seclocaldispatch raise1secactualavailability
#> 1                      5                      1                    532.0000
#> 2                      4                      1                    491.0009
#> 3                      5                      1                    492.0000
#> 4                      2                      1                    478.0009
#> 5                      2                      1                    492.0009
#> 6                      2                      1                    480.0009
#>   lower1secactualavailability ss_solar_availability ss_wind_availability
#> 1                         556                     0            1315.7956
#> 2                         670                     0            1175.4181
#> 3                         554                     0            1149.1721
#> 4                         658                     0            1041.8425
#> 5                         668                     0             995.8429
#> 6                         668                     0             937.0735
#>   bdu_energy_storage bdu_min_avail bdu_max_avail bdu_clearedmw_gen
#> 1        3106.024810          2069          1841               360
#> 2        3071.545310          2069          1841        436.999080
#> 3        3035.042560          1829          1841               462
#> 4        2994.008320          1829          1841        473.999080
#> 5        2961.324850          1829          1841        463.999080
#> 6        2928.163520          1829          1841        539.999080
#>   bdu_clearedmw_load bdu_initial_energy_storage demand_mw
#> 1                  0                3143.692080   5660.10
#> 2                  0                3108.956690   5599.52
#> 3                  0                3076.514940   5524.44
#> 4                  0                3040.241850   5543.36
#> 5                  0                3005.651590   5505.50
#> 6                  0                2976.154390   5471.50
options(op)
# }
```
