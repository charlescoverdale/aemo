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
#> # Retrieved: 2026-12-12 16:48 UTC 
#> # Rows: 6  Cols: 127
#> 
#>        settlementdate runno regionid dispatchinterval intervention totaldemand
#> 1 2026-12-13 01:50:00     1     VIC1      20261212262            0     5047.80
#> 2 2026-12-13 01:55:00     1     VIC1      20261212263            0     4958.18
#> 3 2026-12-13 02:00:00     1     VIC1      20261212264            0     4987.48
#> 4 2026-12-13 02:05:00     1     VIC1      20261212265            0     4974.65
#> 5 2026-12-13 02:10:00     1     VIC1      20261212266            0     4903.40
#> 6 2026-12-13 02:15:00     1     VIC1      20261212267            0     4975.81
#>   availablegeneration availableload demandforecast dispatchablegeneration
#> 1            7977.553          2064            -14                4731.04
#> 2            7976.101          2064            -13                4809.40
#> 3            7975.557          2064            -16                4584.36
#> 4            7978.017          2064            -22                4651.02
#> 5            7983.425          2064            -16                4669.98
#> 6            8014.550          2064            -16                4656.28
#>   dispatchableload netinterchange excessgeneration lower5mindispatch
#> 1                3        -319.76                0              <NA>
#> 2               15        -163.78                0              <NA>
#> 3               33        -436.12                0              <NA>
#> 4               19        -342.63                0              <NA>
#> 5                2        -235.43                0              <NA>
#> 6                2        -321.52                0              <NA>
#>   lower5minimport lower5minlocaldispatch lower5minlocalprice lower5minlocalreq
#> 1            <NA>                  27.00                <NA>              <NA>
#> 2            <NA>                  63.08                <NA>              <NA>
#> 3            <NA>                  33.00                <NA>              <NA>
#> 4            <NA>                 141.00                <NA>              <NA>
#> 5            <NA>                  28.00                <NA>              <NA>
#> 6            <NA>                  29.00                <NA>              <NA>
#>   lower5minprice lower5minreq lower5minsupplyprice lower60secdispatch
#> 1           <NA>         <NA>                 <NA>               <NA>
#> 2           <NA>         <NA>                 <NA>               <NA>
#> 3           <NA>         <NA>                 <NA>               <NA>
#> 4           <NA>         <NA>                 <NA>               <NA>
#> 5           <NA>         <NA>                 <NA>               <NA>
#> 6           <NA>         <NA>                 <NA>               <NA>
#>   lower60secimport lower60seclocaldispatch lower60seclocalprice
#> 1             <NA>                  159.00                 <NA>
#> 2             <NA>                  159.00                 <NA>
#> 3             <NA>                  141.73                 <NA>
#> 4             <NA>                  149.00                 <NA>
#> 5             <NA>                   44.00                 <NA>
#> 6             <NA>                   83.97                 <NA>
#>   lower60seclocalreq lower60secprice lower60secreq lower60secsupplyprice
#> 1               <NA>            <NA>          <NA>                  <NA>
#> 2               <NA>            <NA>          <NA>                  <NA>
#> 3               <NA>            <NA>          <NA>                  <NA>
#> 4               <NA>            <NA>          <NA>                  <NA>
#> 5               <NA>            <NA>          <NA>                  <NA>
#> 6               <NA>            <NA>          <NA>                  <NA>
#>   lower6secdispatch lower6secimport lower6seclocaldispatch lower6seclocalprice
#> 1              <NA>            <NA>                 121.15                <NA>
#> 2              <NA>            <NA>                  31.00                <NA>
#> 3              <NA>            <NA>                  38.00                <NA>
#> 4              <NA>            <NA>                  29.00                <NA>
#> 5              <NA>            <NA>                  32.00                <NA>
#> 6              <NA>            <NA>                  27.00                <NA>
#>   lower6seclocalreq lower6secprice lower6secreq lower6secsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise5mindispatch raise5minimport raise5minlocaldispatch raise5minlocalprice
#> 1              <NA>            <NA>                 178.49                <NA>
#> 2              <NA>            <NA>                 197.00                <NA>
#> 3              <NA>            <NA>                 144.91                <NA>
#> 4              <NA>            <NA>                 177.72                <NA>
#> 5              <NA>            <NA>                 175.33                <NA>
#> 6              <NA>            <NA>                  73.00                <NA>
#>   raise5minlocalreq raise5minprice raise5minreq raise5minsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise60secdispatch raise60secimport raise60seclocaldispatch
#> 1               <NA>             <NA>                      71
#> 2               <NA>             <NA>                      80
#> 3               <NA>             <NA>                      80
#> 4               <NA>             <NA>                      78
#> 5               <NA>             <NA>                      79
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
#> 1                     57                <NA>              <NA>           <NA>
#> 2                     66                <NA>              <NA>           <NA>
#> 3                     57                <NA>              <NA>           <NA>
#> 4                     50                <NA>              <NA>           <NA>
#> 5                     50                <NA>              <NA>           <NA>
#> 6                     51                <NA>              <NA>           <NA>
#>   raise6secreq raise6secsupplyprice aggegatedispatcherror
#> 1         <NA>                 <NA>                  <NA>
#> 2         <NA>                 <NA>                  <NA>
#> 3         <NA>                 <NA>                  <NA>
#> 4         <NA>                 <NA>                  <NA>
#> 5         <NA>                 <NA>                  <NA>
#> 6         <NA>                 <NA>                  <NA>
#>   aggregatedispatcherror         lastchanged initialsupply clearedsupply
#> 1               14.23198 2026/12/13 01:45:02     5119.8768       5093.33
#> 2               15.00087 2026/12/13 01:50:02    5006.15227       5021.57
#> 3               15.04221 2026/12/13 01:55:01     5053.5736        5066.7
#> 4               14.19585 2026/12/13 02:00:03    5060.24713       5038.65
#> 5               12.78080 2026/12/13 02:05:03    4974.62387       4951.71
#> 6               13.43657 2026/12/13 02:10:02    5027.57475       5026.13
#>   lowerregimport lowerreglocaldispatch lowerreglocalreq lowerregreq
#> 1           <NA>                    17             <NA>        <NA>
#> 2           <NA>                    15             <NA>        <NA>
#> 3           <NA>                    10             <NA>        <NA>
#> 4           <NA>                    15             <NA>        <NA>
#> 5           <NA>                    15             <NA>        <NA>
#> 6           <NA>                     5             <NA>        <NA>
#>   raiseregimport raisereglocaldispatch raisereglocalreq raiseregreq
#> 1           <NA>                    62             <NA>        <NA>
#> 2           <NA>                    61             <NA>        <NA>
#> 3           <NA>                    49             <NA>        <NA>
#> 4           <NA>                    73             <NA>        <NA>
#> 5           <NA>                    60             <NA>        <NA>
#> 6           <NA>                    60             <NA>        <NA>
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
#> 1                        1022                         1013
#> 2                        1040                         1023
#> 3                        1042                         1024
#> 4                        1049                         1024
#> 5                        1058                         1027
#> 6                        1082                         1024
#>   raise5minactualavailability raiseregactualavailability
#> 1                        1011                   877.5078
#> 2                        1021                   882.0000
#> 3                        1021                   967.9908
#> 4                        1020                   901.1780
#> 5                        1021                   899.6679
#> 6                        1014                  1015.9991
#>   lower6secactualavailability lower60secactualavailability
#> 1                         917                          958
#> 2                         917                          958
#> 3                         910                          951
#> 4                         867                          888
#> 5                         918                          959
#> 6                         868                          909
#>   lower5minactualavailability lowerregactualavailability lorsurplus lrcsurplus
#> 1                         968                   1554.494       <NA>       <NA>
#> 2                         968                   1560.650       <NA>       <NA>
#> 3                         961                   1507.765       <NA>       <NA>
#> 4                         898                   1529.649       <NA>       <NA>
#> 5                         969                   1689.604       <NA>       <NA>
#> 6                         919                   1567.324       <NA>       <NA>
#>   totalintermittentgeneration demand_and_nonschedgen     uigf
#> 1                      21.255               5114.585 45.55294
#> 2                      22.440               5044.010 38.10097
#> 3                      22.865               5089.565 36.55741
#> 4                      24.665               5063.315  39.0167
#> 5                      22.845               4974.555 38.42485
#> 6                      22.850               5048.980 52.54996
#>   semischedule_clearedmw semischedule_compliancemw ss_solar_uigf ss_wind_uigf
#> 1               45.55294                         0             0     45.55294
#> 2               38.10097                         0             0     38.10097
#> 3               36.55741                         0             0     36.55741
#> 4               39.01670                         0             0      39.0167
#> 5               38.42485                         0             0     38.42485
#> 6               52.54996                         0             0     52.54996
#>   ss_solar_clearedmw ss_wind_clearedmw ss_solar_compliancemw
#> 1                  0          45.55294                     0
#> 2                  0          38.10097                     0
#> 3                  0          36.55741                     0
#> 4                  0          39.01670                     0
#> 5                  0          38.42485                     0
#> 6                  0          52.54996                     0
#>   ss_wind_compliancemw wdr_initialmw wdr_available wdr_dispatched
#> 1                    0             0             0              0
#> 2                    0             0             0              0
#> 3                    0             0             0              0
#> 4                    0             0             0              0
#> 5                    0             0             0              0
#> 6                    0             0             0              0
#>   raise1seclocaldispatch lower1seclocaldispatch raise1secactualavailability
#> 1                      7                      1                         596
#> 2                     13                      1                         604
#> 3                     12                      1                         603
#> 4                     13                      1                         603
#> 5                     13                      1                         603
#> 6                     10                      1                         600
#>   lower1secactualavailability ss_solar_availability ss_wind_availability
#> 1                         674                     0             45.55294
#> 2                         674                     0             38.10097
#> 3                         667                     0             36.55741
#> 4                         664                     0             39.01670
#> 5                         674                     0             38.42485
#> 6                         674                     0             52.54996
#>   bdu_energy_storage bdu_min_avail bdu_max_avail bdu_clearedmw_gen
#> 1          1242.4289          2064          1039                19
#> 2        1239.169360          2064          1047                15
#> 3        1238.845750          2064          1048                 1
#> 4        1238.052950          2064          1048                39
#> 5        1234.598690          2064          1052                20
#> 6        1229.957740          2064          1069                 0
#>   bdu_clearedmw_load bdu_initial_energy_storage demand_mw
#> 1                  3                  1247.1364   5047.80
#> 2                 15                  1241.0187   4958.18
#> 3                 33                1238.516290   4987.48
#> 4                 19                1239.574090   4974.65
#> 5                  2                1237.665960   4903.40
#> 6                  2                1233.208070   4975.81
options(op)
# }
```
