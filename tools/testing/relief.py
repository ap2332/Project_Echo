"""Measure the two matched environment videos from the repository root."""
from alder import compare


if __name__ == "__main__":
    compare(("alder", "relief"), ("1.3.10", "1.3.11"))
