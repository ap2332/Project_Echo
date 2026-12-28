"""Run from the project root with NumPy and FFmpeg."""
from paint import main


if __name__ == "__main__":
    main([("1.3.13", "Paint"), ("1.3.14", "Coat")], "reports/coat_regions.csv")
