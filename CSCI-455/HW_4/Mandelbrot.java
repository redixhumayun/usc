import java.awt.Color;
import java.awt.Graphics;
import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;

class Mandelbrot {
	int xtable[][];
	int xRes;
	int yRes;
	double cxMin;
	double cyMin;
	double cxMax;
	double cyMax;
	ColorList colors;

	Mandelbrot(int xRes, int yRes, double cxMin, double cxMax, double cyMin, double cyMax) {
		this.xtable = new int[xRes][yRes];
		this.xRes = xRes;
		this.yRes = yRes;
		this.cxMin = cxMin;
		this.cyMin = cyMin;
		this.cxMax = cxMax;
		this.cyMax = cyMax;
		this.colors = new ColorList();

		for (int px = 0; px < xRes; px++) {
			for (int py = 0; py < yRes; py++) {
				double real = cxMin + (double) py / (xRes - 1) * (cxMax - cxMin);
				double imaginary = cyMin + (double) px / (yRes - 1) * (cyMax - cyMin);
				ComplexNumber c = new ComplexNumber(real, imaginary);
				ComplexNumber z = new ComplexNumber(0, 0);

				int maxIter = 255;
				int iter = 0;

				while (iter < maxIter && z.abs() < 2) {
					z = z.squared().add(c);
					iter++;
				}
				this.xtable[px][py] = iter;
			}
		}
	}

	void setPixel(Graphics g, int x, int y, int red, int green, int blue) {
		Color color = new Color(red, green, blue);
		g.setColor(color);
		g.drawLine(x, y, x, y);
	}

	void displayFractal(Graphics g) {
		for (int px = 0; px < this.xRes; px++) {
			for (int py = 0; py < this.yRes; py++) {
				int index = this.xtable[px][py];
				Color color = this.colors.colList.get(index);
				this.setPixel(g, px, py, color.getRed(), color.getGreen(), color.getBlue());
			}
		}
	}

	void saveFractal(String filename) {
		try (BufferedWriter bw = new BufferedWriter(new FileWriter(filename))) {
			bw.write("P3");
			bw.newLine();
			bw.write(xRes + " " + yRes);
			bw.newLine();
			bw.write("255");
			bw.newLine();
			for (int py = 0; py < this.yRes; py++) {
				for (int px = 0; px < this.xRes; px++) {
					int index = this.xtable[px][py];
					Color color = this.colors.colList.get(index);
					bw.write(color.getRed() + " " + color.getGreen() + " " + color.getBlue());
					bw.newLine();
				}
			}
		} catch (IOException e) {
			e.printStackTrace();
		}
	}
}
