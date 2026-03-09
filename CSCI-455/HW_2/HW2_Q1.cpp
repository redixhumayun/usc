#include <cassert>
#include <iostream>

using namespace std;

class array2D {
protected:
  float **xtable;
  int xRes;
  int yRes;

public:
  array2D(int xResolution, int yResolution) {
    assert(xResolution > 0 && yResolution > 0);
    this->xRes = xResolution;
    this->yRes = yResolution;
    this->xtable = new float *[yResolution];
    for (int i = 0; i < yResolution; i++) {
      this->xtable[i] = new float[xResolution];
    }
  }

  array2D(const array2D &other) = delete;
  array2D &operator=(const array2D &other) = delete;

  void getSize(int &xResolution, int &yResolution) {
    xResolution = this->xRes;
    yResolution = this->yRes;
  }

  void setValue(int x, int y, float value) {
    assert(x >= 0 && x < xRes);
    assert(y >= 0 && y < yRes);
    this->xtable[y][x] = value;
  }

  float getValue(int x, int y) {
    assert(x >= 0 && x < xRes);
    assert(y >= 0 && y < yRes);
    return this->xtable[y][x];
  }

  ~array2D() {
    for (int i = 0; i < this->yRes; i++) {
      delete[] this->xtable[i];
    }
    delete[] this->xtable;
  }
};

int main() {
  array2D *a = new array2D(320, 240);
  int xRes, yRes;
  a->getSize(xRes, yRes);
  for (int i = 0; i < yRes; i++) {
    for (int j = 0; j < xRes; j++) {
      a->setValue(j, i, 100); // constant value of 100 at all locations
    }
  }
  for (int i = 0; i < yRes; i++) {
    for (int j = 0; j < xRes; j++) {
      cout << a->getValue(j, i) << " ";
    }
    cout << endl;
  }
  delete a;
}
