--In order for this code to work I made several assumptions:
--1. The procedure test_2 has a signature: date - timestamp(z) - date, so i must parse the values as the corresponding types, otherwise the values from VALUES would be parsed as text, and calling test_2 with the signature would break (postgres would not find a matching procedure, because it does not implicitly cast text to date/timestamp)
--2. the code is not a stored procedure: i assumed it is not used further. so there is no need to store it
--3. test_2 procedure does not have a commit inside
--4. timestamp in postgres has 1 microsecond accuracy so 2025-02-12 09:38:25.999982000 would be 2025-02-12 09:38:25.999982 and etc
--5. number of the step step_id is used so that in case the order of calling is not date ascending 
--6. not an assumption but an observation: each call's 3rd argument  equals the previous call's 1st argument
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN 
        SELECT 
            p1::date AS param1,
            p2::timestamp AS param2,
            COALESCE(LAG(p1::date) OVER (ORDER BY step_id), '2025-01-28'::date) AS param3
        FROM (
            VALUES 
                (1,  '2025-02-06', '2025-02-12 09:38:25.999982000'),
                (2,  '2025-02-14', '2025-02-14 16:17:14.095384000'),
                (3,  '2025-02-20', '2025-02-21 08:41:53.643244000'),
                (4,  '2025-02-25', '2025-03-11 15:52:28.575590000'),
                (5,  '2025-03-06', '2025-03-13 15:35:21.729785000'),
                (6,  '2025-03-13', '2025-03-13 16:32:27.178218000'),
                (7,  '2025-03-20', '2025-03-26 08:35:19.585812000'),
                (8,  '2025-03-27', '2025-03-28 07:23:03.611707000'),
                (9,  '2025-04-07', '2025-04-08 18:57:03.804270000'),
                (10, '2025-04-10', '2025-04-15 11:19:51.275211000'),
                (11, '2025-04-14', '2025-04-15 14:34:32.097939000'),
                (12, '2025-04-24', '2025-04-24 14:41:48.705573000'),
                (13, '2025-05-02', '2025-05-08 11:05:44.640510000'),
                (14, '2025-05-15', '2025-05-21 10:00:08.361011000'),
                (15, '2025-05-22', '2025-05-28 08:07:06.096731000'),
                (16, '2025-05-29', '2025-05-30 10:01:45.906511000'),
                (17, '2025-06-05', '2025-06-09 09:22:04.668390000'),
                (18, '2025-06-19', '2025-07-03 08:27:40.115104000'),
                (19, '2025-06-26', '2025-07-03 09:15:38.292950000'),
                (20, '2025-07-03', '2025-07-07 10:53:30.915895000')
        ) AS t(step_id, p1, p2)
        ORDER BY step_id
    LOOP
        CALL test_2(r.param1, r.param2, r.param3);
    END LOOP;
END $$;
