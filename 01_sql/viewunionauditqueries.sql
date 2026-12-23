SELECT control_code, COUNT(*) AS exceptions, SUM(exposure_aed) AS total_exposure
FROM vw_pbi_control_exceptions
GROUP BY control_code
ORDER BY control_code;