from datetime import date


def overdue_days(due_date: date, return_date: date) -> int:
    """Pure business-rule helper used by tests and documentation examples."""
    return max((return_date - due_date).days, 0)


def calculate_fine(due_date: date, return_date: date, daily_rate: float = 5.0) -> float:
    if daily_rate < 0:
        raise ValueError("daily_rate cannot be negative")
    return round(overdue_days(due_date, return_date) * daily_rate, 2)


def test_on_time_return_has_no_fine():
    assert calculate_fine(date(2026, 12, 20), date(2026, 12, 20)) == 0


def test_early_return_has_no_fine():
    assert calculate_fine(date(2026, 12, 20), date(2026, 12, 18)) == 0


def test_five_days_overdue_at_five_rupees_per_day():
    assert calculate_fine(date(2026, 12, 20), date(2026, 12, 25), 5) == 25


def test_negative_rate_is_rejected():
    try:
        calculate_fine(date(2026, 12, 20), date(2026, 12, 25), -1)
    except ValueError:
        return
    assert False, "Expected ValueError for negative daily rate"
