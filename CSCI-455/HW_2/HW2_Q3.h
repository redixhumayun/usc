#include <string>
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

class PGMImage : public array2D {
protected:
  std::string filename;

public:
  PGMImage(int xResolution, int yResolution, const std::string &imageFileName);
  void getResolution(int &xResolution, int &yResolution);
  void setPixel(int x, int y, float value);
  float getPixel(int x, int y);
  void writeFile();
};

class ComplexNumber {
protected:
  double real;
  double imaginary;

public:
  ComplexNumber(double i, double j);
  ComplexNumber add(ComplexNumber &c2) const;
  ComplexNumber squared() const;
  ComplexNumber operator+(const ComplexNumber &other) const;
  double abs() const;
  void prt() const;
};