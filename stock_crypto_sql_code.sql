CREATE DATABASE IF NOT EXISTS stock_crypto_project;

USE stock_crypto_project;
CREATE TABLE IF NOT EXISTS asset_summary ( 
    asset_id INT ,
    symbol VARCHAR(30), 
    asset_type varchar(30),
    observations INT,
    avg_close DOUBLE,
    min_close DOUBLE,
    max_close DOUBLE,
    avg_volume DOUBLE,
    avg_volatility DOUBLE,
    worst_drawdown DOUBLE
);
SELECT *
FROM asset_summary
LIMIT 10;
SELECT COUNT(*) AS total_records
FROM asset_summary;
SELECT  asset_type , COUNT(*) AS total_assets
FROM asset_summary
GROUP BY asset_type ;
#--Average Closing Price--
SELECT asset_type,
    ROUND(AVG(avg_close), 2) AS average_price
FROM asset_summary
GROUP BY asset_type;
#Top 10 Highest-Priced Assets
SELECT symbol, asset_type,
    ROUND(avg_close, 2) AS average_price
FROM asset_summary
ORDER BY avg_close DESC
LIMIT 10;

#top 10 Most Volatile Assets

USE stock_crypto_project;

SELECT
    symbol,
    asset_type,
    ROUND(avg_volatility_24h_pct, 2) AS volatility
FROM asset_summary
WHERE avg_volatility_24h_pct IS NOT NULL
ORDER BY avg_volatility_24h_pct DESC
LIMIT 10;
#stock vs Crypto Volatility
USE stock_crypto_project;

SELECT
    asset_type,
    ROUND(AVG(avg_volatility_24h_pct), 2)
        AS average_volatility
FROM asset_summary
GROUP BY asset_type;

#Top 10 Lowest Volatility Assets

SELECT
    symbol,
    asset_type,
    ROUND(avg_volatility_24h_pct, 2) AS volatility
FROM asset_summary
WHERE avg_volatility_24h_pct IS NOT NULL
ORDER BY avg_volatility_24h_pct ASC
LIMIT 10;

#Create Risk Categories

SELECT
    symbol,
    asset_type,
    ROUND(avg_volatility_24h_pct, 2) AS volatility,

    CASE
        WHEN avg_volatility_24h_pct IS NULL THEN 'UNKNOWN'
        WHEN avg_volatility_24h_pct < 1 THEN 'LOW'
        WHEN avg_volatility_24h_pct < 3 THEN 'MEDIUM'
        ELSE 'HIGH'
    END AS risk_level

FROM asset_summary;

#Count Assets by Risk Level

SELECT
    risk_level,
    COUNT(*) AS total_assets
FROM (
    SELECT
        CASE
            WHEN avg_volatility_24h_pct IS NULL THEN 'UNKNOWN'
            WHEN avg_volatility_24h_pct < 1 THEN 'LOW'
            WHEN avg_volatility_24h_pct < 3 THEN 'MEDIUM'
            ELSE 'HIGH'
        END AS risk_level
    FROM asset_summary
) AS risk_data
GROUP BY risk_level
ORDER BY total_assets DESC;

#Worst Drawdown Analysis

SELECT
    symbol,
    asset_type,
    ROUND(worst_drawdown_pct, 2) AS drawdown
FROM asset_summary
WHERE worst_drawdown_pct IS NOT NULL
ORDER BY worst_drawdown_pct ASC
LIMIT 10;

#----====ADVANCED SQL=====------

#Rank Assets by Volatility

SELECT
    symbol,
    asset_type,
    ROUND(avg_volatility_24h_pct, 2) AS volatility,

    DENSE_RANK() OVER (
        ORDER BY avg_volatility_24h_pct DESC
    ) AS volatility_rank

FROM asset_summary
WHERE avg_volatility_24h_pct IS NOT NULL;

#---Rank Stocks and Crypto Separately---

SELECT
    symbol,
    asset_type,
    ROUND(avg_volatility_24h_pct, 2) AS volatility,

    DENSE_RANK() OVER (
        PARTITION BY asset_type
        ORDER BY avg_volatility_24h_pct DESC
    ) AS category_rank

FROM asset_summary
WHERE avg_volatility_24h_pct IS NOT NULL;

# --Assets Above Average Volatility--

SELECT
    a.symbol,
    a.asset_type,
    ROUND(a.avg_volatility_24h_pct, 2) AS volatility
FROM asset_summary a
WHERE a.avg_volatility_24h_pct > (
    SELECT AVG(b.avg_volatility_24h_pct)
    FROM asset_summary b
    WHERE b.asset_type = a.asset_type
)
ORDER BY a.avg_volatility_24h_pct DESC;


#<<<<<<<<<<<  CREATE SQL VIEWS FOR POWER BI   >>>>>>>>>>>>>>

# Market Overview View

CREATE OR REPLACE VIEW market_overview AS

SELECT
    asset_type,
    COUNT(*) AS total_assets,
    ROUND(AVG(avg_close), 2) AS avg_price,
    ROUND(AVG(avg_volume), 2) AS avg_volume,
    ROUND(AVG(avg_volatility_24h_pct), 2)
        AS avg_volatility

FROM asset_summary
GROUP BY asset_type;

SELECT * FROM market_overview;

# Risk Dashboard View

CREATE OR REPLACE VIEW risk_dashboard AS

SELECT
    symbol,
    asset_type,
    avg_close,
    avg_volatility_24h_pct,
    worst_drawdown_pct,

    CASE
        WHEN avg_volatility_24h_pct IS NULL THEN 'UNKNOWN'
        WHEN avg_volatility_24h_pct < 1 THEN 'LOW'
        WHEN avg_volatility_24h_pct < 3 THEN 'MEDIUM'
        ELSE 'HIGH'
    END AS risk_level

FROM asset_summary;


SELECT * FROM risk_dashboard;

# VERIFY ALL SQL VIEWS


USE stock_crypto_project;

SHOW FULL TABLES
WHERE Table_type = 'VIEW';

SELECT * FROM market_overview;

SELECT * FROM risk_dashboard;


