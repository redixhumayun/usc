#include <cassert>
#include <cmath>
#include <fstream>
#include <iostream>
#include <stdexcept>

#include "HW2_Q3EC1.h"

using namespace std;

array2D::array2D(int xResolution, int yResolution) {
  assert(xResolution > 0 && yResolution > 0);
  this->xRes = xResolution;
  this->yRes = yResolution;
  this->xtable = new float *[yResolution];
  for (int i = 0; i < yResolution; i++) {
    this->xtable[i] = new float[xResolution];
  }
}

void array2D::getSize(int &xResolution, int &yResolution) {
  xResolution = this->xRes;
  yResolution = this->yRes;
}

void array2D::setValue(int x, int y, float value) {
  assert(x >= 0 && x < xRes);
  assert(y >= 0 && y < yRes);
  this->xtable[y][x] = value;
}

float array2D::getValue(int x, int y) {
  assert(x >= 0 && x < xRes);
  assert(y >= 0 && y < yRes);
  return this->xtable[y][x];
}

array2D::~array2D() {
  for (int i = 0; i < this->yRes; i++) {
    delete[] this->xtable[i];
  }
  delete[] this->xtable;
}

PGMImage::PGMImage(int xResolution, int yResolution, const string &fileName)
    : array2D(xResolution, yResolution) {
  this->filename = fileName;
}

void PGMImage::getResolution(int &xResolution, int &yResolution) {
  xResolution = this->xRes;
  yResolution = this->yRes;
}

void PGMImage::setPixel(int x, int y, float value) {
  array2D::setValue(x, y, value);
}

float PGMImage::getPixel(int x, int y) { return array2D::getValue(x, y); }

void PGMImage::writeFile() {
  ofstream out(this->filename);
  if (!out) {
    throw runtime_error("error opening output stream");
  }

  out << "P2\n";
  out << this->xRes << " " << this->yRes << "\n";
  out << "255\n";

  for (int i = 0; i < this->yRes; i++) {
    for (int j = 0; j < this->xRes; j++) {
      out << this->xtable[i][j] << " ";
    }
    out << "\n";
  }
}

ComplexNumber::ComplexNumber(double i, double j) {
  this->real = i;
  this->imaginary = j;
}

ComplexNumber ComplexNumber::add(ComplexNumber &c2) const {
  double real = this->real + c2.real;
  double imaginary = this->imaginary + c2.imaginary;
  return ComplexNumber(real, imaginary);
}

ComplexNumber ComplexNumber::squared() const {
  double new_real = pow(this->real, 2) - pow(this->imaginary, 2);
  double new_imag = 2 * this->real * this->imaginary;
  return ComplexNumber(new_real, new_imag);
}

ComplexNumber ComplexNumber::operator+(const ComplexNumber &other) const {
  return ComplexNumber(this->real + other.real,
                       this->imaginary + other.imaginary);
}

double ComplexNumber::abs() const {
  return sqrt(pow(this->real, 2) + pow(this->imaginary, 2));
}

void ComplexNumber::prt() const {
  cout << this->real << "," << this->imaginary << endl;
}

int main() {
  PGMImage image = PGMImage(640, 480, "fractal_ec1.pgm");
  double cxmin = -0.9, cxmax = -0.5, cymin = 0.0, cymax = 0.3;
  int xRes, yRes;
  image.getResolution(xRes, yRes);
  for (int i = 0; i < yRes; i++) {
    for (int j = 0; j < xRes; j++) {
      double real = cxmin + (j * 1.0) / (xRes - 1) * (cxmax - cxmin);
      double imaginary = cymin + (i * 1.0) / (yRes - 1) * (cymax - cymin);
      ComplexNumber c = ComplexNumber(real, imaginary);
      ComplexNumber z = ComplexNumber(0, 0);
      int maxIter = 255;
      int iter = 0;

      while (iter < maxIter && z.abs() < 2) {
        z = z.squared() + c;
        iter++;
      }

      if (z.abs() >= 2) {
        image.setPixel(j, i, iter);
      } else {
        image.setPixel(j, i, 0);
      }
    }
  }
  image.writeFile();
}
