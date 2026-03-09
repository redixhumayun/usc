class array2D {
protected:
  float **xtable;
  int xRes;
  int yRes;

public:
  array2D(int xResolution, int yResolution);
  array2D(const array2D &other) = delete;
  array2D &operator=(const array2D &other) = delete;

  void getSize(int &xResolution, int &yResolution);
  void setValue(int x, int y, float value);
  float getValue(int x, int y);

  ~array2D();
};
