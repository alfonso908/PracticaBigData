-- 04_palabras_caracteristicas_1_vs_5.sql
-- Subpregunta 4: ¿qué palabras distinguen las reseñas de 1 estrella de las de 5?
-- Método (skill text-metrics-by-group):
--   * Frecuencia DOCUMENTAL: cada palabra cuenta una vez por reseña (list_distinct).
--   * log-odds con suavizado +1: ln( odds(palabra | 5★) / odds(palabra | 1★) ).
--     > 0 = típica de 5★, < 0 = típica de 1★.
--   * Solo palabras presentes en >= 2.000 reseñas de 1★+5★ del train (evita palabras raras con odds extremos).
--   * Se calcula también en test (50.000 reseñas independientes) para comprobar que se replica.
WITH docs AS (
    SELECT split, stars,
           list_distinct(regexp_extract_all(lower(text), '[a-z]+(?:''[a-z]+)*')) AS toks
    FROM reviews
    WHERE stars IN (1, 5)
),
n AS (
    SELECT split,
           count(*) FILTER (stars = 1) AS n1,
           count(*) FILTER (stars = 5) AS n5
    FROM docs GROUP BY split
),
df AS (
    SELECT split, word,
           count(*) FILTER (stars = 1) AS df1,
           count(*) FILTER (stars = 5) AS df5
    FROM (SELECT split, stars, unnest(toks) AS word FROM docs)
    GROUP BY split, word
),
lo AS (
    SELECT df.*, n.n1, n.n5,
           ln( ((df5 + 1.0) / (n5 - df5 + 1.0)) / ((df1 + 1.0) / (n1 - df1 + 1.0)) ) AS log_odds
    FROM df JOIN n USING (split)
),
train AS (SELECT * FROM lo WHERE split = 'train' AND df1 + df5 >= 2000),
test_n AS (SELECT n1, n5 FROM n WHERE split = 'test'),
test  AS (SELECT * FROM lo WHERE split = 'test'),
ranked AS (
    SELECT train.*,
           row_number() OVER (ORDER BY log_odds DESC, word) AS rank_5star,
           row_number() OVER (ORDER BY log_odds ASC,  word) AS rank_1star
    FROM train
)
SELECT
    CASE WHEN r.rank_5star <= 25 THEN '5_estrellas' ELSE '1_estrella' END AS typical_of,
    CASE WHEN r.rank_5star <= 25 THEN r.rank_5star ELSE r.rank_1star END  AS rank,
    r.word,
    r.n1                                    AS train_n_1star,
    r.n5                                    AS train_n_5star,
    r.df1                                   AS train_df_1star,
    r.df5                                   AS train_df_5star,
    round(100.0 * r.df1 / r.n1, 2)          AS train_pct_1star,
    round(100.0 * r.df5 / r.n5, 2)          AS train_pct_5star,
    round(r.log_odds, 3)                    AS train_log_odds,
    tn.n1                                   AS test_n_1star,
    tn.n5                                   AS test_n_5star,
    coalesce(t.df1, 0)                      AS test_df_1star,
    coalesce(t.df5, 0)                      AS test_df_5star,
    -- si la palabra no aparece en test, log-odds con df = 0 (suavizado)
    round(coalesce(t.log_odds, 0), 3)       AS test_log_odds,
    sign(r.log_odds) = sign(coalesce(t.log_odds, 0)) AS same_sign_in_test
FROM ranked r
CROSS JOIN test_n tn
LEFT JOIN test t USING (word)
WHERE r.rank_5star <= 25 OR r.rank_1star <= 25
ORDER BY typical_of DESC, rank;
