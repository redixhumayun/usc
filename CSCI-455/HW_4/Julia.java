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

class Julia {
	private int[][] xtable;
	private int xRes;
	private int yRes;
	private double zxMin;
	private double zyMin;
	private double zxMax;
	private double zyMax;
	private ColorList colors;

	Julia(int xRes, int yRes, double zxMin, double zxMax, double zyMin, double zyMax) {
		this.xtable = new int[xRes][yRes];
		this.xRes = xRes;
		this.yRes = yRes;
		this.zxMin = zxMin;
		this.zyMin = zyMin;
		this.zxMax = zxMax;
		this.zyMax = zyMax;
		this.colors = new ColorList();

		ComplexNumber c = new ComplexNumber(-0.7, 0.27015);
		for (int py = 0; py < yRes; py++) {
			for (int px = 0; px < xRes; px++) {
				double real = zxMin + (double) px / (xRes - 1) * (zxMax - zxMin);
				double imaginary = zyMin + (double) py / (yRes - 1) * (zyMax - zyMin);
				ComplexNumber z = new ComplexNumber(real, imaginary);

				int maxIter = 200;
				int iter = 0;

				while (iter < maxIter && z.abs() < 2) {
					z = z.squared().add(c);
					iter++;
				}
				if (z.abs() >= 2) {
					this.xtable[px][py] = iter;
				} else {
					this.xtable[px][py] = 0;
				}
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
		double zxMin = -1.5;
		double zxMax = 1.5;
		double zyMin = -1;
		double zyMax = 1;

		Julia julia = new Julia(xRes, yRes, zxMin, zxMax, zyMin, zyMax);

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

		julia.displayFractal(graphics);
		julia.saveFractal("julia.ppm");

		jframe.setVisible(true);
		jframe.pack();
		jframe.setResizable(false);
	}
}
