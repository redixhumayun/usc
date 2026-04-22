import java.util.ArrayList;
import java.util.Random;
import java.awt.Color;

class ColorList {
  public ArrayList<Color> colList = new ArrayList<>();

  ColorList() {
    Random rng = new Random();
    for(int i = 0; i < 256; i++) {
      int red = rng.nextInt(256);
      int green = rng.nextInt(256);
      int blue = rng.nextInt(256);
      Color color = new Color(red, green, blue);
      colList.add(color);
    }
  }
}