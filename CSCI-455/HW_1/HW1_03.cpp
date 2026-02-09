#include <cmath>
#include <iostream>
#include <limits>
#include <random>

using namespace std;

void print_stars(const vector<int> &buckets, int numbers_to_generate) {
  for (const int &x : buckets) {
    int n_asterisks = floor(100.0 * x / numbers_to_generate);
    for (int i = 0; i < n_asterisks; i++) {
      cout << "*";
    }
    cout << endl;
  }
}

vector<int> generate_pareto_values(int number, double a) {
  mt19937 gen(42);
  uniform_real_distribution<double> real_dist(0, 1);

  double smallest = numeric_limits<double>::max();
  double largest = -numeric_limits<double>::max();

  for (int i = 0; i < number; i++) {
    double U = real_dist(gen);
    double p = 1.0 / pow(U, 1.0 / a);
    if (p < smallest) {
      smallest = p;
    }
    if (p > largest) {
      largest = p;
    }
  }

  vector<int> buckets(10);
  gen.seed(42);
  for (int i = 0; i < number; i++) {
    double U = real_dist(gen);
    double p = 1.0 / pow(U, 1.0 / a);
    double p_norm = (p - smallest) / (largest - smallest);
    int bin = floor(p_norm * 10);
    if (bin == 10) {
      buckets[bin - 1] += 1;
    } else {
      buckets[bin] += 1;
    }
  }

  return buckets;
}

int main() {
  auto numbers_to_generate = 500;
  auto buckets = generate_pareto_values(numbers_to_generate, 4.8);
  print_stars(buckets, numbers_to_generate);
  return 0;
}