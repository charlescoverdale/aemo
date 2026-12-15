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
#> # Retrieved: 2026-12-15 20:01 UTC 
#> # Rows: 6  Cols: 127
#> 
#>        settlementdate runno regionid dispatchinterval intervention totaldemand
#> 1 2026-12-16 05:05:00     1     VIC1      20261216013            0     4932.17
#> 2 2026-12-16 05:10:00     1     VIC1      20261216014            0     5009.91
#> 3 2026-12-16 05:15:00     1     VIC1      20261216015            0     5055.09
#> 4 2026-12-16 05:20:00     1     VIC1      20261216016            0     5036.12
#> 5 2026-12-16 05:25:00     1     VIC1      20261216017            0     5102.83
#> 6 2026-12-16 05:30:00     1     VIC1      20261216018            0     5090.69
#>   availablegeneration availableload demandforecast dispatchablegeneration
#> 1            9290.087          2152             23                4936.09
#> 2            9281.439          2152             22                5013.44
#> 3            9204.551          2152             28                4939.55
#> 4            9186.286          2152             29                4890.29
#> 5            9214.965          2152             29                4989.97
#> 6            9234.718          2152             27                4882.72
#>   dispatchableload netinterchange excessgeneration lower5mindispatch
#> 1                0           3.92                0              <NA>
#> 2                0           3.53                0              <NA>
#> 3                0        -115.54                0              <NA>
#> 4                2        -147.83                0              <NA>
#> 5                0        -112.87                0              <NA>
#> 6                0        -207.97                0              <NA>
#>   lower5minimport lower5minlocaldispatch lower5minlocalprice lower5minlocalreq
#> 1            <NA>                     78                <NA>              <NA>
#> 2            <NA>                     78                <NA>              <NA>
#> 3            <NA>                     83                <NA>              <NA>
#> 4            <NA>                     83                <NA>              <NA>
#> 5            <NA>                     82                <NA>              <NA>
#> 6            <NA>                     82                <NA>              <NA>
#>   lower5minprice lower5minreq lower5minsupplyprice lower60secdispatch
#> 1           <NA>         <NA>                 <NA>               <NA>
#> 2           <NA>         <NA>                 <NA>               <NA>
#> 3           <NA>         <NA>                 <NA>               <NA>
#> 4           <NA>         <NA>                 <NA>               <NA>
#> 5           <NA>         <NA>                 <NA>               <NA>
#> 6           <NA>         <NA>                 <NA>               <NA>
#>   lower60secimport lower60seclocaldispatch lower60seclocalprice
#> 1             <NA>                      87                 <NA>
#> 2             <NA>                      87                 <NA>
#> 3             <NA>                      97                 <NA>
#> 4             <NA>                      97                 <NA>
#> 5             <NA>                      97                 <NA>
#> 6             <NA>                      97                 <NA>
#>   lower60seclocalreq lower60secprice lower60secreq lower60secsupplyprice
#> 1               <NA>            <NA>          <NA>                  <NA>
#> 2               <NA>            <NA>          <NA>                  <NA>
#> 3               <NA>            <NA>          <NA>                  <NA>
#> 4               <NA>            <NA>          <NA>                  <NA>
#> 5               <NA>            <NA>          <NA>                  <NA>
#> 6               <NA>            <NA>          <NA>                  <NA>
#>   lower6secdispatch lower6secimport lower6seclocaldispatch lower6seclocalprice
#> 1              <NA>            <NA>                  77.14                <NA>
#> 2              <NA>            <NA>                  80.00                <NA>
#> 3              <NA>            <NA>                  65.52                <NA>
#> 4              <NA>            <NA>                  87.00                <NA>
#> 5              <NA>            <NA>                  86.00                <NA>
#> 6              <NA>            <NA>                  86.00                <NA>
#>   lower6seclocalreq lower6secprice lower6secreq lower6secsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise5mindispatch raise5minimport raise5minlocaldispatch raise5minlocalprice
#> 1              <NA>            <NA>                 122.74                <NA>
#> 2              <NA>            <NA>                 190.00                <NA>
#> 3              <NA>            <NA>                 163.12                <NA>
#> 4              <NA>            <NA>                 138.95                <NA>
#> 5              <NA>            <NA>                 178.19                <NA>
#> 6              <NA>            <NA>                 196.23                <NA>
#>   raise5minlocalreq raise5minprice raise5minreq raise5minsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise60secdispatch raise60secimport raise60seclocaldispatch
#> 1               <NA>             <NA>                   64.00
#> 2               <NA>             <NA>                   64.00
#> 3               <NA>             <NA>                  116.00
#> 4               <NA>             <NA>                  116.00
#> 5               <NA>             <NA>                   95.00
#> 6               <NA>             <NA>                   99.85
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
#> 1                     43                <NA>              <NA>           <NA>
#> 2                     36                <NA>              <NA>           <NA>
#> 3                     90                <NA>              <NA>           <NA>
#> 4                     86                <NA>              <NA>           <NA>
#> 5                     68                <NA>              <NA>           <NA>
#> 6                     81                <NA>              <NA>           <NA>
#>   raise6secreq raise6secsupplyprice aggegatedispatcherror
#> 1         <NA>                 <NA>                  <NA>
#> 2         <NA>                 <NA>                  <NA>
#> 3         <NA>                 <NA>                  <NA>
#> 4         <NA>                 <NA>                  <NA>
#> 5         <NA>                 <NA>                  <NA>
#> 6         <NA>                 <NA>                  <NA>
#>   aggregatedispatcherror         lastchanged initialsupply clearedsupply
#> 1                2.08746 2026/12/16 05:00:02    4932.62536       4958.56
#> 2                8.35380 2026/12/16 05:05:03    5006.36476       5032.32
#> 3                8.43237 2026/12/16 05:10:02    5051.57311       5082.48
#> 4               15.12006 2026/12/16 05:15:02    5024.61052       5065.79
#> 5               20.05567 2026/12/16 05:20:01    5084.42486       5133.54
#> 6               17.00105 2026/12/16 05:25:01    5079.67682       5110.88
#>   lowerregimport lowerreglocaldispatch lowerreglocalreq lowerregreq
#> 1           <NA>                    25             <NA>        <NA>
#> 2           <NA>                    28             <NA>        <NA>
#> 3           <NA>                    10             <NA>        <NA>
#> 4           <NA>                    40             <NA>        <NA>
#> 5           <NA>                    40             <NA>        <NA>
#> 6           <NA>                    20             <NA>        <NA>
#>   raiseregimport raisereglocaldispatch raisereglocalreq raiseregreq
#> 1           <NA>                     4             <NA>        <NA>
#> 2           <NA>                    73             <NA>        <NA>
#> 3           <NA>                     0             <NA>        <NA>
#> 4           <NA>                    70             <NA>        <NA>
#> 5           <NA>                    55             <NA>        <NA>
#> 6           <NA>                   128             <NA>        <NA>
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
#> 1                        1120                         1100
#> 2                        1110                         1089
#> 3                        1203                         1139
#> 4                        1150                         1113
#> 5                        1178                         1117
#> 6                        1129                         1081
#>   raise5minactualavailability raiseregactualavailability
#> 1                        1061                   910.4372
#> 2                        1088                   871.9000
#> 3                        1105                   843.4591
#> 4                        1084                   920.2211
#> 5                        1079                   821.2000
#> 6                        1057                   852.1000
#>   lower6secactualavailability lower60secactualavailability
#> 1                         770                          792
#> 2                         828                          849
#> 3                         927                          969
#> 4                         928                          969
#> 5                         927                          969
#> 6                         927                          969
#>   lower5minactualavailability lowerregactualavailability lorsurplus lrcsurplus
#> 1                         802                   1666.298       <NA>       <NA>
#> 2                         859                   1911.798       <NA>       <NA>
#> 3                         979                   1932.397       <NA>       <NA>
#> 4                         979                   1883.897       <NA>       <NA>
#> 5                         978                   1923.153       <NA>       <NA>
#> 6                         978                   1885.785       <NA>       <NA>
#>   totalintermittentgeneration demand_and_nonschedgen      uigf
#> 1                    43.31774               5001.878 765.08695
#> 2                    41.68942               5074.009 759.43879
#> 3                    42.11701               5124.597  733.5508
#> 4                    41.47208               5107.262 723.28629
#> 5                    43.08101               5176.621 775.96539
#> 6                    45.04067               5155.921  801.7177
#>   semischedule_clearedmw semischedule_compliancemw ss_solar_uigf ss_wind_uigf
#> 1               765.0870                         0       5.20368    759.88327
#> 2               759.4388                         0      12.55308    746.88571
#> 3               733.5508                         0      23.04773    710.50307
#> 4               723.2863                         0      41.86681    681.41948
#> 5               775.9654                         0      72.29004    703.67535
#> 6               801.7177                         0     111.85965    689.85805
#>   ss_solar_clearedmw ss_wind_clearedmw ss_solar_compliancemw
#> 1            5.20368          759.8833                     0
#> 2           12.55308          746.8857                     0
#> 3           23.04773          710.5031                     0
#> 4           41.86681          681.4195                     0
#> 5           72.29004          703.6753                     0
#> 6          111.85965          689.8581                     0
#>   ss_wind_compliancemw wdr_initialmw wdr_available wdr_dispatched
#> 1                    0             0             0              0
#> 2                    0             0             0              0
#> 3                    0             0             0              0
#> 4                    0             0             0              0
#> 5                    0             0             0              0
#> 6                    0             0             0              0
#>   raise1seclocaldispatch lower1seclocaldispatch raise1secactualavailability
#> 1                 112.06                  16.36                         628
#> 2                 107.80                  16.30                         617
#> 3                 148.94                  16.27                         695
#> 4                 109.88                  16.43                         642
#> 5                 147.00                  16.38                         672
#> 6                 159.00                  16.35                         636
#>   lower1secactualavailability ss_solar_availability ss_wind_availability
#> 1                         677               5.20368             759.8833
#> 2                         719              12.55308             746.8857
#> 3                         729              23.04773             710.5031
#> 4                         729              41.86681             681.4195
#> 5                         729              72.29004             703.6753
#> 6                         729             111.85965             689.8581
#>   bdu_energy_storage bdu_min_avail bdu_max_avail bdu_clearedmw_gen
#> 1          1633.8785          2152          1667               318
#> 2        1600.773670          2152          1664               391
#> 3        1568.484450          2152          1613               338
#> 4        1541.110250          2152          1607               289
#> 5        1515.026790          2152          1583               326
#> 6        1494.018390          2152          1577               188
#>   bdu_clearedmw_load bdu_initial_energy_storage demand_mw
#> 1                  0                1653.658510   4932.17
#> 2                  0                1632.842530   5009.91
#> 3                  0                1600.166230   5055.09
#> 4                  2                  1568.9220   5036.12
#> 5                  0                1542.455620   5102.83
#> 6                  0                1517.491670   5090.69
options(op)
# }
```
