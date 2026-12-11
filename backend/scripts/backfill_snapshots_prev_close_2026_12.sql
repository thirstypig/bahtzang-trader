-- Backfill plan_snapshots for portfolios 7 (Conservative) and 8 (Aggressive), 2026-11-10..2026-12-10.
-- Audit P1-2: snapshots were valued at the PREVIOUS trading day's close (bar request ended at
-- midnight). This revalues each day's holdings (from executed trades) at that day's Alpaca close.
-- Cash is unchanged. Each UPDATE only applies if total_value still equals the stored (wrong) value.
-- Generated read-only on 2026-12-10; review, then run once.
BEGIN;
UPDATE plan_snapshots SET invested_value=1945.7300, total_value=10004.2900, pnl=4.2900, pnl_pct=0.0429 WHERE portfolio_id=7 AND date='2026-11-10' AND total_value=10000.0000;
UPDATE plan_snapshots SET invested_value=3915.3300, total_value=10014.5600, pnl=14.5600, pnl_pct=0.1456 WHERE portfolio_id=7 AND date='2026-11-11' AND total_value=10004.2900;
UPDATE plan_snapshots SET invested_value=5833.8000, total_value=9988.0100, pnl=-11.9900, pnl_pct=-0.1199 WHERE portfolio_id=7 AND date='2026-11-12' AND total_value=10014.5600;
UPDATE plan_snapshots SET invested_value=6706.4200, total_value=10013.4300, pnl=13.4300, pnl_pct=0.1343 WHERE portfolio_id=7 AND date='2026-11-13' AND total_value=9988.0100;
UPDATE plan_snapshots SET invested_value=6664.7000, total_value=9971.7100, pnl=-28.2900, pnl_pct=-0.2829 WHERE portfolio_id=7 AND date='2026-11-16' AND total_value=10013.4300;
UPDATE plan_snapshots SET invested_value=4816.6700, total_value=9897.1800, pnl=-102.8200, pnl_pct=-1.0282 WHERE portfolio_id=7 AND date='2026-11-17' AND total_value=9971.7100;
UPDATE plan_snapshots SET invested_value=2920.7200, total_value=9865.4000, pnl=-134.6000, pnl_pct=-1.3460 WHERE portfolio_id=7 AND date='2026-11-18' AND total_value=9864.9600;
UPDATE plan_snapshots SET invested_value=2821.9800, total_value=9811.8700, pnl=-188.1300, pnl_pct=-1.8813 WHERE portfolio_id=7 AND date='2026-11-19' AND total_value=9856.8200;
UPDATE plan_snapshots SET invested_value=2820.4400, total_value=9810.3300, pnl=-189.6700, pnl_pct=-1.8967 WHERE portfolio_id=7 AND date='2026-11-20' AND total_value=9811.8700;
UPDATE plan_snapshots SET invested_value=1891.2800, total_value=9820.3500, pnl=-179.6500, pnl_pct=-1.7965 WHERE portfolio_id=7 AND date='2026-11-23' AND total_value=9810.3300;
UPDATE plan_snapshots SET invested_value=2876.0400, total_value=9869.6700, pnl=-130.3300, pnl_pct=-1.3033 WHERE portfolio_id=7 AND date='2026-11-24' AND total_value=9820.3500;
UPDATE plan_snapshots SET invested_value=2873.6200, total_value=9867.2500, pnl=-132.7500, pnl_pct=-1.3275 WHERE portfolio_id=7 AND date='2026-11-25' AND total_value=9869.6700;
UPDATE plan_snapshots SET invested_value=4833.3800, total_value=9902.6700, pnl=-97.3300, pnl_pct=-0.9733 WHERE portfolio_id=7 AND date='2026-11-27' AND total_value=9867.2500;
UPDATE plan_snapshots SET invested_value=5287.1800, total_value=9876.0200, pnl=-123.9800, pnl_pct=-1.2398 WHERE portfolio_id=7 AND date='2026-11-30' AND total_value=9902.6700;
UPDATE plan_snapshots SET invested_value=6257.7500, total_value=9879.8000, pnl=-120.2000, pnl_pct=-1.2020 WHERE portfolio_id=7 AND date='2026-12-01' AND total_value=9876.0200;
UPDATE plan_snapshots SET invested_value=6305.6100, total_value=9927.6600, pnl=-72.3400, pnl_pct=-0.7234 WHERE portfolio_id=7 AND date='2026-12-02' AND total_value=9879.8000;
UPDATE plan_snapshots SET invested_value=6298.8100, total_value=9920.8600, pnl=-79.1400, pnl_pct=-0.7914 WHERE portfolio_id=7 AND date='2026-12-03' AND total_value=9927.6600;
UPDATE plan_snapshots SET invested_value=6300.3400, total_value=9922.3900, pnl=-77.6100, pnl_pct=-0.7761 WHERE portfolio_id=7 AND date='2026-12-04' AND total_value=9920.8600;
UPDATE plan_snapshots SET invested_value=6253.9300, total_value=9875.9800, pnl=-124.0200, pnl_pct=-1.2402 WHERE portfolio_id=7 AND date='2026-12-07' AND total_value=9922.3900;
UPDATE plan_snapshots SET invested_value=5764.4700, total_value=9858.2100, pnl=-141.7900, pnl_pct=-1.4179 WHERE portfolio_id=7 AND date='2026-12-08' AND total_value=9875.9800;
UPDATE plan_snapshots SET invested_value=5747.6600, total_value=9841.4000, pnl=-158.6000, pnl_pct=-1.5860 WHERE portfolio_id=7 AND date='2026-12-09' AND total_value=9858.2100;
UPDATE plan_snapshots SET invested_value=4699.5900, total_value=9726.6300, pnl=-273.3700, pnl_pct=-2.7337 WHERE portfolio_id=7 AND date='2026-12-10' AND total_value=9819.3000;
UPDATE plan_snapshots SET invested_value=3891.4600, total_value=10008.5800, pnl=8.5800, pnl_pct=0.0858 WHERE portfolio_id=8 AND date='2026-11-10' AND total_value=10000.0000;
UPDATE plan_snapshots SET invested_value=7830.6600, total_value=10029.1200, pnl=29.1200, pnl_pct=0.2912 WHERE portfolio_id=8 AND date='2026-11-11' AND total_value=10008.5800;
UPDATE plan_snapshots SET invested_value=9959.0100, total_value=9976.4100, pnl=-23.5900, pnl_pct=-0.2359 WHERE portfolio_id=8 AND date='2026-11-12' AND total_value=10029.1200;
UPDATE plan_snapshots SET invested_value=10007.4800, total_value=10024.8800, pnl=24.8800, pnl_pct=0.2488 WHERE portfolio_id=8 AND date='2026-11-13' AND total_value=9976.4100;
UPDATE plan_snapshots SET invested_value=9952.1200, total_value=9969.5200, pnl=-30.4800, pnl_pct=-0.3048 WHERE portfolio_id=8 AND date='2026-11-16' AND total_value=10024.8800;
UPDATE plan_snapshots SET invested_value=7939.9600, total_value=9847.7600, pnl=-152.2400, pnl_pct=-1.5224 WHERE portfolio_id=8 AND date='2026-11-17' AND total_value=9969.5200;
UPDATE plan_snapshots SET invested_value=5453.4700, total_value=9783.5300, pnl=-216.4700, pnl_pct=-2.1647 WHERE portfolio_id=8 AND date='2026-11-18' AND total_value=9783.3200;
UPDATE plan_snapshots SET invested_value=5853.2900, total_value=9682.1300, pnl=-317.8700, pnl_pct=-3.1787 WHERE portfolio_id=8 AND date='2026-11-19' AND total_value=9783.5300;
UPDATE plan_snapshots SET invested_value=5831.3500, total_value=9657.1900, pnl=-342.8100, pnl_pct=-3.4281 WHERE portfolio_id=8 AND date='2026-11-20' AND total_value=9682.1300;
UPDATE plan_snapshots SET invested_value=3782.5600, total_value=9677.2300, pnl=-322.7700, pnl_pct=-3.2277 WHERE portfolio_id=8 AND date='2026-11-23' AND total_value=9657.1900;
UPDATE plan_snapshots SET invested_value=5752.0800, total_value=9775.8700, pnl=-224.1300, pnl_pct=-2.2413 WHERE portfolio_id=8 AND date='2026-11-24' AND total_value=9677.2300;
UPDATE plan_snapshots SET invested_value=7677.0800, total_value=9788.6300, pnl=-211.3700, pnl_pct=-2.1137 WHERE portfolio_id=8 AND date='2026-11-25' AND total_value=9775.8700;
UPDATE plan_snapshots SET invested_value=9666.7600, total_value=9859.4700, pnl=-140.5300, pnl_pct=-1.4053 WHERE portfolio_id=8 AND date='2026-11-27' AND total_value=9788.6300;
UPDATE plan_snapshots SET invested_value=9603.2600, total_value=9795.9700, pnl=-204.0300, pnl_pct=-2.0403 WHERE portfolio_id=8 AND date='2026-11-30' AND total_value=9859.4700;
UPDATE plan_snapshots SET invested_value=9589.7000, total_value=9782.4100, pnl=-217.5900, pnl_pct=-2.1759 WHERE portfolio_id=8 AND date='2026-12-01' AND total_value=9795.9700;
UPDATE plan_snapshots SET invested_value=9853.2900, total_value=9875.4800, pnl=-124.5200, pnl_pct=-1.2452 WHERE portfolio_id=8 AND date='2026-12-02' AND total_value=9782.4100;
UPDATE plan_snapshots SET invested_value=9670.6800, total_value=9864.5000, pnl=-135.5000, pnl_pct=-1.3550 WHERE portfolio_id=8 AND date='2026-12-03' AND total_value=9875.4800;
UPDATE plan_snapshots SET invested_value=9887.1700, total_value=9908.6900, pnl=-91.3100, pnl_pct=-0.9131 WHERE portfolio_id=8 AND date='2026-12-04' AND total_value=9864.5000;
UPDATE plan_snapshots SET invested_value=9818.8900, total_value=9840.4100, pnl=-159.5900, pnl_pct=-1.5959 WHERE portfolio_id=8 AND date='2026-12-07' AND total_value=9908.6900;
UPDATE plan_snapshots SET invested_value=9612.3600, total_value=9799.2900, pnl=-200.7100, pnl_pct=-2.0071 WHERE portfolio_id=8 AND date='2026-12-08' AND total_value=9838.9100;
UPDATE plan_snapshots SET invested_value=7660.8400, total_value=9771.4500, pnl=-228.5500, pnl_pct=-2.2855 WHERE portfolio_id=8 AND date='2026-12-09' AND total_value=9799.2900;
UPDATE plan_snapshots SET invested_value=7512.4600, total_value=9623.0700, pnl=-376.9300, pnl_pct=-3.7693 WHERE portfolio_id=8 AND date='2026-12-10' AND total_value=9771.4500;
COMMIT;
