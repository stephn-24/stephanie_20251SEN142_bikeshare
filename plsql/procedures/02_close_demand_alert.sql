

CREATE OR REPLACE PROCEDURE PRC_CLOSE_DEMAND_ALERT (
    p_alert_id     IN DEMAND_ALERT.ALERT_ID%TYPE,
    p_rows_closed  IN OUT PLS_INTEGER
)
IS
    v_alert_status DEMAND_ALERT.ALERT_STATUS%TYPE;
    v_initial_count PLS_INTEGER;

    e_invalid_alert_id EXCEPTION;
    e_alert_already_closed EXCEPTION;

BEGIN
    -- Preserve the caller's initial counter value.
    v_initial_count := NVL(p_rows_closed, 0);
    p_rows_closed := v_initial_count;

    SAVEPOINT sp_close_alert;

    -- Validate the alert ID.
    IF p_alert_id IS NULL OR p_alert_id <= 0 THEN
        RAISE e_invalid_alert_id;
    END IF;

    -- Check whether the alert exists and get its current status.
    SELECT ALERT_STATUS
    INTO v_alert_status
    FROM DEMAND_ALERT
    WHERE ALERT_ID = p_alert_id;

    -- Only open alerts can be closed.
    IF v_alert_status = 'CLOSED' THEN
        RAISE e_alert_already_closed;
    END IF;

    -- Close the alert.
    UPDATE DEMAND_ALERT
    SET ALERT_STATUS = 'CLOSED'
    WHERE ALERT_ID = p_alert_id
      AND ALERT_STATUS = 'OPEN';

    -- Add the number of updated rows to the caller's counter.
    p_rows_closed := p_rows_closed + SQL%ROWCOUNT;

EXCEPTION
    WHEN e_invalid_alert_id THEN
        ROLLBACK TO sp_close_alert;
        p_rows_closed := v_initial_count;

        RAISE_APPLICATION_ERROR(
            -20011,
            'Invalid alert ID. A positive alert ID is required.'
        );

    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_close_alert;
        p_rows_closed := v_initial_count;

        RAISE_APPLICATION_ERROR(
            -20012,
            'The specified demand alert does not exist.'
        );

    WHEN e_alert_already_closed THEN
        ROLLBACK TO sp_close_alert;
        p_rows_closed := v_initial_count;

        RAISE_APPLICATION_ERROR(
            -20013,
            'This demand alert is already closed.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO sp_close_alert;
        p_rows_closed := v_initial_count;

        RAISE_APPLICATION_ERROR(
            -20014,
            'Could not close the demand alert: ' || SQLERRM
        );
END;
/
