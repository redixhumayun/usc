import java.awt.Color;
import java.awt.Dimension;
import java.awt.GridLayout;

import javax.swing.JFrame;
import javax.swing.JPanel;

class ColorStrips {
  public static void main(String[] args) {
    ColorList cols = new ColorList();
    JFrame frame = new JFrame();
    frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
    frame.setLayout(new GridLayout(256, 1));

    for(int i = 0; i < 256; i++) {
      Color color = cols.colList.get(i);
      JPanel panel = new JPanel();
      panel.setBackground(color);
      panel.setPreferredSize(new Dimension(100, 4));
      frame.add(panel);
    }

    frame.pack();
    frame.setVisible(true);
  }  
}
