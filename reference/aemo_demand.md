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
#> # Retrieved: 2026-12-26 18:23 UTC 
#> # Rows: 6  Cols: 127
#> 
#>        settlementdate runno regionid dispatchinterval intervention totaldemand
#> 1 2026-12-27 03:25:00     1     VIC1      20261226281            0     4149.66
#> 2 2026-12-27 03:30:00     1     VIC1      20261226282            0     4148.07
#> 3 2026-12-27 03:35:00     1     VIC1      20261226283            0     4163.20
#> 4 2026-12-27 03:40:00     1     VIC1      20261226284            0     4155.96
#> 5 2026-12-27 03:45:00     1     VIC1      20261226285            0     4161.35
#> 6 2026-12-27 03:50:00     1     VIC1      20261226286            0     4171.35
#>   availablegeneration availableload demandforecast dispatchablegeneration
#> 1            8928.310          2350             -1                4192.31
#> 2            8922.136          2350             -1                4251.14
#> 3            8911.276          2350             -1                4425.96
#> 4            8829.019          2262              0                4351.50
#> 5            8790.519          2260              1                4247.52
#> 6            8796.650          2260              2                4102.65
#>   dispatchableload netinterchange excessgeneration lower5mindispatch
#> 1                0          42.65                0              <NA>
#> 2                0         103.06                0              <NA>
#> 3                0         262.76                0              <NA>
#> 4               11         184.54                0              <NA>
#> 5                0          86.17                0              <NA>
#> 6                0         -68.70                0              <NA>
#>   lower5minimport lower5minlocaldispatch lower5minlocalprice lower5minlocalreq
#> 1            <NA>                     74                <NA>              <NA>
#> 2            <NA>                     74                <NA>              <NA>
#> 3            <NA>                     79                <NA>              <NA>
#> 4            <NA>                     80                <NA>              <NA>
#> 5            <NA>                     79                <NA>              <NA>
#> 6            <NA>                     79                <NA>              <NA>
#>   lower5minprice lower5minreq lower5minsupplyprice lower60secdispatch
#> 1           <NA>         <NA>                 <NA>               <NA>
#> 2           <NA>         <NA>                 <NA>               <NA>
#> 3           <NA>         <NA>                 <NA>               <NA>
#> 4           <NA>         <NA>                 <NA>               <NA>
#> 5           <NA>         <NA>                 <NA>               <NA>
#> 6           <NA>         <NA>                 <NA>               <NA>
#>   lower60secimport lower60seclocaldispatch lower60seclocalprice
#> 1             <NA>                      89                 <NA>
#> 2             <NA>                      88                 <NA>
#> 3             <NA>                      94                 <NA>
#> 4             <NA>                      95                 <NA>
#> 5             <NA>                      94                 <NA>
#> 6             <NA>                      94                 <NA>
#>   lower60seclocalreq lower60secprice lower60secreq lower60secsupplyprice
#> 1               <NA>            <NA>          <NA>                  <NA>
#> 2               <NA>            <NA>          <NA>                  <NA>
#> 3               <NA>            <NA>          <NA>                  <NA>
#> 4               <NA>            <NA>          <NA>                  <NA>
#> 5               <NA>            <NA>          <NA>                  <NA>
#> 6               <NA>            <NA>          <NA>                  <NA>
#>   lower6secdispatch lower6secimport lower6seclocaldispatch lower6seclocalprice
#> 1              <NA>            <NA>                  78.00                <NA>
#> 2              <NA>            <NA>                  78.00                <NA>
#> 3              <NA>            <NA>                  83.00                <NA>
#> 4              <NA>            <NA>                  82.20                <NA>
#> 5              <NA>            <NA>                  84.00                <NA>
#> 6              <NA>            <NA>                  45.58                <NA>
#>   lower6seclocalreq lower6secprice lower6secreq lower6secsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise5mindispatch raise5minimport raise5minlocaldispatch raise5minlocalprice
#> 1              <NA>            <NA>                 114.00                <NA>
#> 2              <NA>            <NA>                 114.00                <NA>
#> 3              <NA>            <NA>                 121.25                <NA>
#> 4              <NA>            <NA>                 113.00                <NA>
#> 5              <NA>            <NA>                 117.00                <NA>
#> 6              <NA>            <NA>                 117.00                <NA>
#>   raise5minlocalreq raise5minprice raise5minreq raise5minsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise60secdispatch raise60secimport raise60seclocaldispatch
#> 1               <NA>             <NA>                   91.00
#> 2               <NA>             <NA>                  113.00
#> 3               <NA>             <NA>                  112.01
#> 4               <NA>             <NA>                  115.00
#> 5               <NA>             <NA>                  119.00
#> 6               <NA>             <NA>                  117.00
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
#> 1                     93                <NA>              <NA>           <NA>
#> 2                     99                <NA>              <NA>           <NA>
#> 3                     87                <NA>              <NA>           <NA>
#> 4                     88                <NA>              <NA>           <NA>
#> 5                     91                <NA>              <NA>           <NA>
#> 6                     65                <NA>              <NA>           <NA>
#>   raise6secreq raise6secsupplyprice aggegatedispatcherror
#> 1         <NA>                 <NA>                  <NA>
#> 2         <NA>                 <NA>                  <NA>
#> 3         <NA>                 <NA>                  <NA>
#> 4         <NA>                 <NA>                  <NA>
#> 5         <NA>                 <NA>                  <NA>
#> 6         <NA>                 <NA>                  <NA>
#>   aggregatedispatcherror         lastchanged initialsupply clearedsupply
#> 1               11.12778 2026/12/27 03:20:02    4168.88392       4181.78
#> 2                6.82394 2026/12/27 03:25:02    4176.08339       4177.85
#> 3                1.82216 2026/12/27 03:30:01    4193.63739       4181.46
#> 4               -0.21693 2026/12/27 03:35:02    4178.31831       4200.05
#> 5                1.01612 2026/12/27 03:40:02    4203.24519        4182.2
#> 6                3.56336 2026/12/27 03:45:02    4188.56152       4200.38
#>   lowerregimport lowerreglocaldispatch lowerreglocalreq lowerregreq
#> 1           <NA>                    15             <NA>        <NA>
#> 2           <NA>                    30             <NA>        <NA>
#> 3           <NA>                    15             <NA>        <NA>
#> 4           <NA>                    30             <NA>        <NA>
#> 5           <NA>                    30             <NA>        <NA>
#> 6           <NA>                    15             <NA>        <NA>
#>   raiseregimport raisereglocaldispatch raisereglocalreq raiseregreq
#> 1           <NA>                     0             <NA>        <NA>
#> 2           <NA>                     2             <NA>        <NA>
#> 3           <NA>                     1             <NA>        <NA>
#> 4           <NA>                    34             <NA>        <NA>
#> 5           <NA>                     0             <NA>        <NA>
#> 6           <NA>                    79             <NA>        <NA>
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
#> 1                      1022.0                       1013.0
#> 2                      1009.5                        999.5
#> 3                      1008.5                        999.5
#> 4                      1011.0                       1000.0
#> 5                      1020.0                       1010.0
#> 6                       993.5                        976.5
#>   raise5minactualavailability raiseregactualavailability
#> 1                       941.0                   766.1555
#> 2                       929.5                   804.9991
#> 3                       927.5                   677.7333
#> 4                       928.0                   797.9991
#> 5                       933.0                   855.9991
#> 6                       925.5                   853.9991
#>   lower6secactualavailability lower60secactualavailability
#> 1                        1009                         1051
#> 2                         901                          942
#> 3                         906                          948
#> 4                        1014                         1056
#> 5                         907                          948
#> 6                         906                          948
#>   lower5minactualavailability lowerregactualavailability lorsurplus lrcsurplus
#> 1                        1060                   1722.585       <NA>       <NA>
#> 2                         952                   1579.641       <NA>       <NA>
#> 3                         957                   1705.485       <NA>       <NA>
#> 4                        1066                   1788.429       <NA>       <NA>
#> 5                         957                   1527.741       <NA>       <NA>
#> 6                         957                   1529.585       <NA>       <NA>
#>   totalintermittentgeneration demand_and_nonschedgen      uigf
#> 1                      59.275               4241.055 225.30959
#> 2                      55.920               4233.770 234.13609
#> 3                      57.950               4239.410 228.27551
#> 4                      54.125               4254.175 207.01935
#> 5                      50.850               4233.050 172.51909
#> 6                      49.990               4250.370 174.65023
#>   semischedule_clearedmw semischedule_compliancemw ss_solar_uigf ss_wind_uigf
#> 1               225.3096                         0             0    225.30959
#> 2               234.1361                         0             0    234.13609
#> 3               228.2755                         0             0    228.27551
#> 4               207.0194                         0             0    207.01935
#> 5               172.5191                         0             0    172.51909
#> 6               174.6502                         0             0    174.65023
#>   ss_solar_clearedmw ss_wind_clearedmw ss_solar_compliancemw
#> 1                  0          225.3096                     0
#> 2                  0          234.1361                     0
#> 3                  0          228.2755                     0
#> 4                  0          207.0194                     0
#> 5                  0          172.5191                     0
#> 6                  0          174.6502                     0
#>   ss_wind_compliancemw wdr_initialmw wdr_available wdr_dispatched
#> 1                    0             0             0              0
#> 2                    0             0             0              0
#> 3                    0             0             0              0
#> 4                    0             0             0              0
#> 5                    0             0             0              0
#> 6                    0             0             0              0
#>   raise1seclocaldispatch lower1seclocaldispatch raise1secactualavailability
#> 1                 158.84                      1                       533.0
#> 2                  55.00                      1                       520.5
#> 3                  59.32                      1                       520.5
#> 4                  57.67                      1                       523.0
#> 5                  79.00                      1                       532.0
#> 6                  59.00                      1                       524.5
#>   lower1secactualavailability ss_solar_availability ss_wind_availability
#> 1                         722                     0             225.3096
#> 2                         614                     0             234.1361
#> 3                         616                     0             228.2755
#> 4                         724                     0             207.0194
#> 5                         616                     0             172.5191
#> 6                         616                     0             174.6502
#>   bdu_energy_storage bdu_min_avail bdu_max_avail bdu_clearedmw_gen
#> 1        1831.494120          2350          1516                34
#> 2        1828.551320          2350          1501                84
#> 3        1623.475850          2350          1496        279.683440
#> 4        1581.818010          2262          1435               251
#> 5        1580.799420          2260          1431               178
#> 6        1596.297410          2260          1434                31
#>   bdu_clearedmw_load bdu_initial_energy_storage demand_mw
#> 1                  0                1834.853350   4149.66
#> 2                  0                1833.560080   4148.07
#> 3                  0                1639.090510   4163.20
#> 4                 11                1605.029850   4155.96
#> 5                  0                1599.705180   4161.35
#> 6                  0                1607.068410   4171.35
options(op)
# }
```
