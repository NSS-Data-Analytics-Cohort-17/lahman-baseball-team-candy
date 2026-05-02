---------------q1
SELECT DISTINCT yearid
FROM appearances
UNION 
SELECT DISTINCT yearid
FROM collegeplaying;
-----------------------q1 ---------153 years of baseball

----------------q2
SELECT DISTINCT namefirst, namelast, height, g_all, teamid
FROM people
JOIN appearances USING(playerid)
JOIN teams USING(teamid)
ORDER BY height;
------------------------EDDIE GAEDEL 

----q3
SELECT DISTINCT namefirst, namelast, schoolname, SUM(salary) AS total_salary
FROM collegeplaying INNER JOIN people USING (playerid)
					INNER JOIN schools USING (schoolid)
					INNER JOIN salaries USING (playerid)
WHERE schoolname ILIKE '%Vanderbilt%'
GROUP BY namefirst, namelast, schoolname
ORDER BY total_salary DESC;

-------------------
----q4
SELECT DISTINCT SUM(po) AS put_outs,
	CASE WHEN pos = 'OF' THEN 'outfielder'
		 WHEN pos IN ('SS', '1B', '2B', '3B') THEN 'infielder'
		 ELSE 'battery' END AS fielding_groups
FROM fielding
WHERE yearid = 2016
GROUP BY fielding_groups
ORDER BY put_outs DESC;
-----------------------------------
----q5
SELECT
	FLOOR(yearid/10)*10 AS decade, 
	ROUND(SUM(so::numeric)/SUM(g::numeric),2) AS SO_per_game,
	ROUND(SUM(hr::numeric)/SUM(g::numeric), 2) AS hr_per_game
FROM pitching
WHERE yearid >1919
GROUP BY decade
ORDER BY decade;
----------------------------
--q6
SELECT namefirst, namelast, playerid, sb::numeric, cs::numeric, cs::numeric+sb::numeric AS attempts,
	ROUND((sb::numeric / (cs::numeric+sb::numeric))*100,2) AS percentage	
FROM batting
	INNER JOIN people USING (playerid)
WHERE yearid= 2016 AND cs+sb > 19
ORDER BY percentage DESC
LIMIT 1;
--------------CHRIS OWINGS----------------------


-----------------q7
SELECT 
	name, yearid,
	w,
	wswin::text
FROM teams
WHERE (wswin = 'N' or wswin IS NULL) AND (yearid > 1969 AND yearid <2017)
ORDER by w DESC;
---------2001 SEATTLE MARINERS--------------------
SELECT 
	name, yearid,
	w,
	wswin::text
FROM teams
WHERE (wswin = 'N' or wswin IS NULL) AND (yearid > 1969 AND yearid <2017)
ORDER by w DESC;
SELECT 
	name, yearid,
	w,
	wswin::text
FROM teams
WHERE (wswin = 'Y') AND (yearid > 1969 AND yearid <2017)
ORDER by w ASC;
--------------1981 LOS ANGELES DODGERS
------------q7
WITH max_wins AS (
    SELECT yearid, MAX(w) AS max_w
    FROM teams
    WHERE yearid BETWEEN 1970 AND 2016
    GROUP BY yearid)	
SELECT 
    ROUND(
        SUM(CASE WHEN wswin = 'Y' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
    2) AS pct_most_wins_won_ws
FROM teams
JOIN max_wins ON teams.yearid = max_wins.yearid 
    AND teams.w = max_wins.max_w;

--------------------q8
SELECT attendance/games as avg_attendance, park, team
FROM homegames
WHERE games >='10' AND year = '2016'
ORDER BY avg_attendance DESC
LIMIT 5;

SELECT attendance/games as avg_attendance, park, team
FROM homegames
WHERE games >='10' AND year = '2016'
ORDER BY avg_attendance ASC
LIMIT 5;
---------------------
-------------q9
SELECT playerid, awardid, lgid  
FROM awardsmanagers
INNER JOIN teams ON awardsmanagers.lgid = teams.lgid
INNER JOIN people ON awardsmanagers.playerid = people.playerid
INNER JOIN managers ON teams.teamid = managers.teamid
WHERE awardid ILIKE '%TSN%' AND awardsmanagers.lgid ILIKE 'AL' OR awardsmanagers.lgid ILIKE 'NL'
ORDER BY awardid;

WITH AL_NL_mgrs AS (
SELECT playerid, COUNT(DISTINCT lgid) 
FROM awardsmanagers
WHERE awardid ILIKE '%TSN%' AND (awardsmanagers.lgid ILIKE 'AL' OR awardsmanagers.lgid ILIKE 'NL')
GROUP BY playerid
HAVING COUNT(DISTINCT lgid) = 2
)
SELECT namefirst||' '|| namelast AS mgr_name, teams.name, managers.yearid, managers.lgid
FROM AL_NL_mgrs
INNER JOIN people ON AL_NL_mgrs.playerid = people.playerid
INNER JOIN awardsmanagers ON AL_NL_mgrs.playerid = awardsmanagers.playerid
INNER JOIN managers ON AL_NL_mgrs.playerid = managers.playerid -----AND awardsmanagers.yearid = managers.yearid AND managers.lgid = awardsmanagers.lgid
INNER JOIN teams ON awardsmanagers.lgid = teams.lgid ----AND awardsmanagers.yearid = teams.yearid AND teams.teamid = managers.teamid
WHERE awardid ILIKE '%TSN%'
ORDER BY name DESC;
---------------------------------------
--q10

WITH max_hr AS (
	SELECT MAX(hr) AS max_hr, playerid
	from batting
	GROUP BY playerid
		)

SELECT yearid, hr, max_hr.playerid, (finalgame::date - debut::DATE)/365 AS years_played, namefirst, namelast
	FROM batting 
	INNER JOIN max_hr ON batting.playerid=max_hr.playerid AND max_hr.playerid = batting.playerid
	INNER JOIN people on people.playerid = batting.playerid
	WHERE max_hr = hr AND yearid=2016 AND hr > 0 AND (finalgame::date - debut::DATE)/365 >=10
	GROUP BY yearid, hr, max_hr.playerid, years_played, namefirst, namelast
	ORDER BY hr DESC;
----------------------------------------------------------------------------
--q11
WITH avg_wins123 AS(SELECT salaries.yearid, teamid, SUM(salary) AS team_budget, teams.w, ROUND(SUM(salary)::numeric / teams.w, 2) AS dollars_per_WIN
FROM salaries INNER JOIN teams USING (teamid, yearid)
WHERE salaries.yearid =2012
GROUP BY salaries.yearid, teamid, teams.w
ORDER BY w DESC
)
SELECT CORR(w, dollars_per_win)
FROM avg_wins123

SELECT salaries.yearid, teamid, SUM(salary) AS team_budget, teams.w, ROUND(SUM(salary)::numeric / teams.w, 2) AS dollars_per_WIN
FROM salaries INNER JOIN teams USING (teamid, yearid)
WHERE salaries.yearid >=2000 AND w > (SELECT AVG(w) 
FROM teams)
GROUP BY salaries.yearid, teamid, teams.w
ORDER BY w DESC

SELECT AVG(w) 
FROM teams
















