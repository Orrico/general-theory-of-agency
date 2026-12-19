"""95% confidence intervals shared by the experiments of this folder."""
import numpy as np

Z = 1.96


def gain_interval(intact, scrambled):
    """Interval of the difference in persistence between two arrays of outcomes."""
    difference = intact.astype(float) - scrambled.astype(float)
    half = Z * difference.std() / np.sqrt(len(difference))
    return difference.mean() - half, difference.mean() + half


def persistence_interval(outcomes):
    """Wilson interval of a persistence, which does not collapse at 0 or 1."""
    n, p = len(outcomes), outcomes.mean()
    scale = 1 + Z * Z / n
    half = Z * np.sqrt(p * (1 - p) / n + Z * Z / 4 / n / n) / scale
    centre = (p + Z * Z / 2 / n) / scale
    return centre - half, centre + half
