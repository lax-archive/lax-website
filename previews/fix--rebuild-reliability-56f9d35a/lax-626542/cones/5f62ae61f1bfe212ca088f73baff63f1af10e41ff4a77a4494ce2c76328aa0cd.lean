-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax626542.MicroBulkTransit
section
namespace Lax626542.MicroBulkTransit

open Real Filter Topology

noncomputable section

/-- Reduced Planck constant, in joule-seconds. -/
def hbar : ℝ := 1.054571817e-34

/-- Speed of light, in metres per second. -/
def c : ℝ := 299792458

/-- Newton's gravitational constant in SI units. -/
def G : ℝ := 6.67430e-11

/-- Cosmological constant used in the calibration, in inverse square metres. -/
def Lam : ℝ := 1.1e-52

/-- The fourth power of the calibrated minimum length. -/
def lmin4 : ℝ := π ^ 2 * G * hbar / (3 * Lam * c ^ 3)

/-- The calibrated minimum length, as the positive fourth root. -/
def lmin : ℝ := √(√lmin4)

end

end Lax626542.MicroBulkTransit
end
