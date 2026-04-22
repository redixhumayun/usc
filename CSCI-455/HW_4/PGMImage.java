import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;

class PGMImage extends Array2D {
  private String filename;

  PGMImage(int xRes, int yRes, String filename) {
    super(xRes, yRes);
    this.filename = filename;
  }

  float getPixel(int x, int y) {
    return this.getValue(x, y);
  }

  void setPixel(int x, int y, float value) {
    this.setValue(x, y, value);
  }

  void writeFile() {
    try (BufferedWriter bw = new BufferedWriter(new FileWriter(this.filename))) {
      bw.write("P2");
      bw.newLine();
      bw.write(xRes + " " + yRes);
      bw.newLine();
      bw.write("255");
      bw.newLine();
      for (int i = 0; i < yRes; i++) {
          for (int j = 0; j < xRes; j++) {
              bw.write((int)getValue(j, i) + " ");
          }
          bw.newLine();
      }
    } catch (IOException e) {
      e.printStackTrace();
    }
  }
}
