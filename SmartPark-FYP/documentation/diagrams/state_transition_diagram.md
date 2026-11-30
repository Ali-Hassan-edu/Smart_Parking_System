# State transitions

Proposed booking states: pending, confirmed, cancelled, expired, completed. Completed does not return to cancelled. Cancelled does not become active without a new reservation.

Slot commercial status, occupancy, and sensor health transition independently.
