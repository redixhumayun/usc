class Array2D {
  private float xtable[][];
  protected int xRes;
  protected int yRes;

  Array2D(int xResolution, int yResolution) {
    this.xRes = xResolution;
    this.yRes = yResolution;
  }

  protected double getXRes() {
    return this.xRes;
  }

  protected double getYRes() {
    return this.yRes;
  }

  protected float getValue(int x, int y) {
    return this.xtable[x][y];
  }

  protected void setValue(int x, int y, float value) {
    this.xtable[x][y] = value;
  }
}
