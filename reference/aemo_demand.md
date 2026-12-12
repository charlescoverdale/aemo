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
#> # Retrieved: 2026-12-12 15:49 UTC 
#> # Rows: 6  Cols: 127
#> 
#>        settlementdate runno regionid dispatchinterval intervention totaldemand
#> 1 2026-12-13 00:50:00     1     VIC1      20261212250            0     5293.22
#> 2 2026-12-13 00:55:00     1     VIC1      20261212251            0     5282.11
#> 3 2026-12-13 01:00:00     1     VIC1      20261212252            0     5262.04
#> 4 2026-12-13 01:05:00     1     VIC1      20261212253            0     5171.96
#> 5 2026-12-13 01:10:00     1     VIC1      20261212254            0     5146.70
#> 6 2026-12-13 01:15:00     1     VIC1      20261212255            0     5159.85
#>   availablegeneration availableload demandforecast dispatchablegeneration
#> 1            8044.022          2064            -22                4950.12
#> 2            8040.423          2049            -22                4867.82
#> 3            8054.705          2064            -21                4949.70
#> 4            8052.281          2064            -19                4970.00
#> 5            8048.386          2064            -25                4902.35
#> 6            8042.894          2064            -21                5001.86
#>   dispatchableload netinterchange excessgeneration lower5mindispatch
#> 1                7        -350.10                0              <NA>
#> 2                3        -417.29                0              <NA>
#> 3                2        -314.34                0              <NA>
#> 4                6        -207.96                0              <NA>
#> 5                9        -253.35                0              <NA>
#> 6                2        -159.99                0              <NA>
#>   lower5minimport lower5minlocaldispatch lower5minlocalprice lower5minlocalreq
#> 1            <NA>                    142                <NA>              <NA>
#> 2            <NA>                    141                <NA>              <NA>
#> 3            <NA>                     27                <NA>              <NA>
#> 4            <NA>                     40                <NA>              <NA>
#> 5            <NA>                     28                <NA>              <NA>
#> 6            <NA>                     40                <NA>              <NA>
#>   lower5minprice lower5minreq lower5minsupplyprice lower60secdispatch
#> 1           <NA>         <NA>                 <NA>               <NA>
#> 2           <NA>         <NA>                 <NA>               <NA>
#> 3           <NA>         <NA>                 <NA>               <NA>
#> 4           <NA>         <NA>                 <NA>               <NA>
#> 5           <NA>         <NA>                 <NA>               <NA>
#> 6           <NA>         <NA>                 <NA>               <NA>
#>   lower60secimport lower60seclocaldispatch lower60seclocalprice
#> 1             <NA>                  103.37                 <NA>
#> 2             <NA>                  103.36                 <NA>
#> 3             <NA>                   93.53                 <NA>
#> 4             <NA>                   49.26                 <NA>
#> 5             <NA>                  157.00                 <NA>
#> 6             <NA>                  156.00                 <NA>
#>   lower60seclocalreq lower60secprice lower60secreq lower60secsupplyprice
#> 1               <NA>            <NA>          <NA>                  <NA>
#> 2               <NA>            <NA>          <NA>                  <NA>
#> 3               <NA>            <NA>          <NA>                  <NA>
#> 4               <NA>            <NA>          <NA>                  <NA>
#> 5               <NA>            <NA>          <NA>                  <NA>
#> 6               <NA>            <NA>          <NA>                  <NA>
#>   lower6secdispatch lower6secimport lower6seclocaldispatch lower6seclocalprice
#> 1              <NA>            <NA>                     32                <NA>
#> 2              <NA>            <NA>                     31                <NA>
#> 3              <NA>            <NA>                     31                <NA>
#> 4              <NA>            <NA>                     32                <NA>
#> 5              <NA>            <NA>                     32                <NA>
#> 6              <NA>            <NA>                     32                <NA>
#>   lower6seclocalreq lower6secprice lower6secreq lower6secsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise5mindispatch raise5minimport raise5minlocaldispatch raise5minlocalprice
#> 1              <NA>            <NA>                 112.42                <NA>
#> 2              <NA>            <NA>                 182.01                <NA>
#> 3              <NA>            <NA>                 191.00                <NA>
#> 4              <NA>            <NA>                 108.20                <NA>
#> 5              <NA>            <NA>                 111.88                <NA>
#> 6              <NA>            <NA>                 105.05                <NA>
#>   raise5minlocalreq raise5minprice raise5minreq raise5minsupplyprice
#> 1              <NA>           <NA>         <NA>                 <NA>
#> 2              <NA>           <NA>         <NA>                 <NA>
#> 3              <NA>           <NA>         <NA>                 <NA>
#> 4              <NA>           <NA>         <NA>                 <NA>
#> 5              <NA>           <NA>         <NA>                 <NA>
#> 6              <NA>           <NA>         <NA>                 <NA>
#>   raise60secdispatch raise60secimport raise60seclocaldispatch
#> 1               <NA>             <NA>                      65
#> 2               <NA>             <NA>                      65
#> 3               <NA>             <NA>                      65
#> 4               <NA>             <NA>                      65
#> 5               <NA>             <NA>                      65
#> 6               <NA>             <NA>                      65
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
#> 2                     55                <NA>              <NA>           <NA>
#> 3                     57                <NA>              <NA>           <NA>
#> 4                     51                <NA>              <NA>           <NA>
#> 5                     57                <NA>              <NA>           <NA>
#> 6                     59                <NA>              <NA>           <NA>
#>   raise6secreq raise6secsupplyprice aggegatedispatcherror
#> 1         <NA>                 <NA>                  <NA>
#> 2         <NA>                 <NA>                  <NA>
#> 3         <NA>                 <NA>                  <NA>
#> 4         <NA>                 <NA>                  <NA>
#> 5         <NA>                 <NA>                  <NA>
#> 6         <NA>                 <NA>                  <NA>
#>   aggregatedispatcherror         lastchanged initialsupply clearedsupply
#> 1                7.96342 2026/12/13 00:45:03    5360.08671       5348.28
#> 2               11.06502 2026/12/13 00:50:02    5347.04982       5334.77
#> 3               11.78696 2026/12/13 00:55:02    5326.21072       5313.07
#> 4               10.94108 2026/12/13 01:00:03    5236.64991       5228.13
#> 5               11.96338 2026/12/13 01:05:02    5219.90227       5205.02
#> 6               12.02879 2026/12/13 01:10:02    5229.47492       5214.28
#>   lowerregimport lowerreglocaldispatch lowerreglocalreq lowerregreq
#> 1           <NA>                    15             <NA>        <NA>
#> 2           <NA>                    15             <NA>        <NA>
#> 3           <NA>                    15             <NA>        <NA>
#> 4           <NA>                    15             <NA>        <NA>
#> 5           <NA>                    15             <NA>        <NA>
#> 6           <NA>                    15             <NA>        <NA>
#>   raiseregimport raisereglocaldispatch raisereglocalreq raiseregreq
#> 1           <NA>                    62             <NA>        <NA>
#> 2           <NA>                    64             <NA>        <NA>
#> 3           <NA>                   104             <NA>        <NA>
#> 4           <NA>                    64             <NA>        <NA>
#> 5           <NA>                    64             <NA>        <NA>
#> 6           <NA>                    64             <NA>        <NA>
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
#> 1                        1095                         1029
#> 2                        1089                         1027
#> 3                        1083                         1027
#> 4                        1077                         1026
#> 5                        1077                         1026
#> 6                        1067                         1023
#>   raise5minactualavailability raiseregactualavailability
#> 1                        1013                   890.5812
#> 2                        1012                   897.9853
#> 3                        1012                   807.8000
#> 4                        1012                   838.8000
#> 5                        1012                   931.0172
#> 6                        1010                   977.8490
#>   lower6secactualavailability lower60secactualavailability
#> 1                         918                          959
#> 2                         917                          958
#> 3                         917                          958
#> 4                         918                          959
#> 5                         918                          959
#> 6                         918                          959
#>   lower5minactualavailability lowerregactualavailability lorsurplus lrcsurplus
#> 1                         969                   1648.337       <NA>       <NA>
#> 2                         968                   1574.493       <NA>       <NA>
#> 3                         968                   1713.915       <NA>       <NA>
#> 4                         969                   1723.187       <NA>       <NA>
#> 5                         969                   1615.605       <NA>       <NA>
#> 6                         969                   1544.450       <NA>       <NA>
#>   totalintermittentgeneration demand_and_nonschedgen      uigf
#> 1                    50.04459               5398.325   95.0222
#> 2                    48.24984               5383.020  92.42336
#> 3                    45.16193               5358.232 107.70476
#> 4                    43.38386               5271.514 104.28067
#> 5                    42.07368               5247.094  99.38643
#> 6                    39.90688               5254.187  96.89396
#>   semischedule_clearedmw semischedule_compliancemw ss_solar_uigf ss_wind_uigf
#> 1               95.02220                         0             0      95.0222
#> 2               92.42336                         0             0     92.42336
#> 3              107.70476                         0             0    107.70476
#> 4              104.28067                         0             0    104.28067
#> 5               99.38643                         0             0     99.38643
#> 6               96.89396                         0             0     96.89396
#>   ss_solar_clearedmw ss_wind_clearedmw ss_solar_compliancemw
#> 1                  0          95.02220                     0
#> 2                  0          92.42336                     0
#> 3                  0         107.70476                     0
#> 4                  0         104.28067                     0
#> 5                  0          99.38643                     0
#> 6                  0          96.89396                     0
#>   ss_wind_compliancemw wdr_initialmw wdr_available wdr_dispatched
#> 1                    0             0             0              0
#> 2                    0             0             0              0
#> 3                    0             0             0              0
#> 4                    0             0             0              0
#> 5                    0             0             0              0
#> 6                    0             0             0              0
#>   raise1seclocaldispatch lower1seclocaldispatch raise1secactualavailability
#> 1                  24.41                      1                         619
#> 2                  27.08                      1                         619
#> 3                   1.00                      1                         617
#> 4                 115.00                      1                         617
#> 5                   5.00                      1                         618
#> 6                   1.00                      1                         612
#>   lower1secactualavailability ss_solar_availability ss_wind_availability
#> 1                         674                     0             95.02220
#> 2                         674                     0             92.42336
#> 3                         674                     0            107.70476
#> 4                         674                     0            104.28067
#> 5                         674                     0             99.38643
#> 6                         674                     0             96.89396
#>   bdu_energy_storage bdu_min_avail bdu_max_avail bdu_clearedmw_gen
#> 1        1307.653180          2064          1061                93
#> 2        1299.655920          2049          1060                18
#> 3        1294.786660          2064          1059                95
#> 4        1289.264780          2064          1057                70
#> 5        1283.415580          2064          1058                60
#> 6        1278.455430          2064          1055                15
#>   bdu_clearedmw_load bdu_initial_energy_storage demand_mw
#> 1                  7                  1318.7493   5293.22
#> 2                  3                1305.646670   5282.11
#> 3                  2                1301.846730   5262.04
#> 4                  6                  1297.0979   5171.96
#> 5                  9                1289.757180   5146.70
#> 6                  2                  1283.1733   5159.85
options(op)
# }
```
