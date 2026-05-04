import java.awt.Color;
import java.awt.Dimension;
import java.awt.Graphics;
import java.awt.GridLayout;
import java.awt.image.BufferedImage;
import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;

import javax.swing.BorderFactory;
import javax.swing.ImageIcon;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JPanel;

class Mandelbrot {
	private int[][] xtable;
	private int xRes;
	private int yRes;
	private double cxMin;
	private double cyMin;
	private double cxMax;
	private double cyMax;
	private ColorList colors;

	Mandelbrot(int xRes, int yRes, double cxMin, double cxMax, double cyMin, double cyMax) {
		this.xtable = new int[xRes][yRes];
		this.xRes = xRes;
		this.yRes = yRes;
		this.cxMin = cxMin;
		this.cyMin = cyMin;
		this.cxMax = cxMax;
		this.cyMax = cyMax;
		this.colors = new ColorList();

		for (int py = 0; py < yRes; py++) {
			for (int px = 0; px < xRes; px++) {
				double real = cxMin + (double) px / (xRes - 1) * (cxMax - cxMin);
				double imaginary = cyMin + (double) py / (yRes - 1) * (cyMax - cyMin);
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

	public static void main(String[] args) {
		int xRes = 640;
		int yRes = 480;
		double cxMin = -2;
		double cxMax = 1;
		double cyMin = -1;
		double cyMax = 1;

		Mandelbrot mandelbrot = new Mandelbrot(xRes, yRes, cxMin, cxMax, cyMin, cyMax);

		JFrame jframe = new JFrame();
		jframe.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

		GridLayout gl = new GridLayout(1, 1);
		gl.setVgap(0);
		gl.setHgap(0);

		jframe.setLayout(gl);

		BufferedImage image = new BufferedImage(xRes, yRes, BufferedImage.TYPE_INT_RGB);
		Graphics graphics = image.createGraphics();

		JPanel panel = new JPanel();
		JLabel label = new JLabel(new ImageIcon(image));
		panel.setPreferredSize(new Dimension(xRes, yRes));
		label.setBorder(BorderFactory.createEmptyBorder(0, 0, 0, 0));
		panel.add(label);
		jframe.add(panel);

		mandelbrot.displayFractal(graphics);
		mandelbrot.saveFractal("mandelbrot.ppm");

		jframe.setVisible(true);
		jframe.pack();
		jframe.setResizable(false);
	}
}
