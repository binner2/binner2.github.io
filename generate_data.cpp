/**
 * @file generate_data.cpp
 * @brief Parametrik İstatistiksel Veri Üretim Sistemi
 * @author Modern C++ Implementation
 * @date 2025-11-23
 *
 * Bu program farklı istatistiksel modeller kullanarak veri üretir.
 * Desteklenen modeller:
 * - Normal (Gaussian) Dağılım
 * - Uniform Dağılım
 * - Exponential Dağılım
 * - Poisson Dağılım
 * - Binomial Dağılım
 * - Gamma Dağılım
 * - Chi-Square Dağılım
 * - Student's t-Dağılım
 */

#include <iostream>
#include <random>
#include <vector>
#include <string>
#include <memory>
#include <map>
#include <fstream>
#include <iomanip>
#include <sstream>
#include <cmath>
#include <algorithm>

// Modern C++ kullanarak soyut istatistiksel model arayüzü
class StatisticalModel {
public:
    virtual ~StatisticalModel() = default;
    virtual double generate() = 0;
    virtual std::string getName() const = 0;
    virtual std::string getDescription() const = 0;
    virtual void printParameters() const = 0;
};

// Normal (Gaussian) Dağılım Modeli
class NormalDistribution : public StatisticalModel {
private:
    std::mt19937 generator;
    std::normal_distribution<double> distribution;
    double mean;
    double stddev;

public:
    NormalDistribution(double mean = 0.0, double stddev = 1.0, unsigned seed = std::random_device{}())
        : generator(seed), distribution(mean, stddev), mean(mean), stddev(stddev) {}

    double generate() override {
        return distribution(generator);
    }

    std::string getName() const override {
        return "Normal Distribution";
    }

    std::string getDescription() const override {
        return "Gaussian distribution - bell curve shape, symmetric around mean";
    }

    void printParameters() const override {
        std::cout << "  Mean (μ): " << mean << "\n";
        std::cout << "  Std Dev (σ): " << stddev << "\n";
    }
};

// Uniform Dağılım Modeli
class UniformDistribution : public StatisticalModel {
private:
    std::mt19937 generator;
    std::uniform_real_distribution<double> distribution;
    double min_val;
    double max_val;

public:
    UniformDistribution(double min_val = 0.0, double max_val = 1.0, unsigned seed = std::random_device{}())
        : generator(seed), distribution(min_val, max_val), min_val(min_val), max_val(max_val) {}

    double generate() override {
        return distribution(generator);
    }

    std::string getName() const override {
        return "Uniform Distribution";
    }

    std::string getDescription() const override {
        return "All values in range [a,b] are equally likely";
    }

    void printParameters() const override {
        std::cout << "  Min (a): " << min_val << "\n";
        std::cout << "  Max (b): " << max_val << "\n";
    }
};

// Exponential Dağılım Modeli
class ExponentialDistribution : public StatisticalModel {
private:
    std::mt19937 generator;
    std::exponential_distribution<double> distribution;
    double lambda;

public:
    ExponentialDistribution(double lambda = 1.0, unsigned seed = std::random_device{}())
        : generator(seed), distribution(lambda), lambda(lambda) {}

    double generate() override {
        return distribution(generator);
    }

    std::string getName() const override {
        return "Exponential Distribution";
    }

    std::string getDescription() const override {
        return "Models time between events in Poisson process";
    }

    void printParameters() const override {
        std::cout << "  Lambda (λ): " << lambda << "\n";
    }
};

// Poisson Dağılım Modeli
class PoissonDistribution : public StatisticalModel {
private:
    std::mt19937 generator;
    std::poisson_distribution<int> distribution;
    double mean;

public:
    PoissonDistribution(double mean = 1.0, unsigned seed = std::random_device{}())
        : generator(seed), distribution(mean), mean(mean) {}

    double generate() override {
        return static_cast<double>(distribution(generator));
    }

    std::string getName() const override {
        return "Poisson Distribution";
    }

    std::string getDescription() const override {
        return "Models number of events occurring in fixed interval";
    }

    void printParameters() const override {
        std::cout << "  Mean (λ): " << mean << "\n";
    }
};

// Binomial Dağılım Modeli
class BinomialDistribution : public StatisticalModel {
private:
    std::mt19937 generator;
    std::binomial_distribution<int> distribution;
    int trials;
    double probability;

public:
    BinomialDistribution(int trials = 10, double probability = 0.5, unsigned seed = std::random_device{}())
        : generator(seed), distribution(trials, probability), trials(trials), probability(probability) {}

    double generate() override {
        return static_cast<double>(distribution(generator));
    }

    std::string getName() const override {
        return "Binomial Distribution";
    }

    std::string getDescription() const override {
        return "Models number of successes in n trials";
    }

    void printParameters() const override {
        std::cout << "  Trials (n): " << trials << "\n";
        std::cout << "  Probability (p): " << probability << "\n";
    }
};

// Gamma Dağılım Modeli
class GammaDistribution : public StatisticalModel {
private:
    std::mt19937 generator;
    std::gamma_distribution<double> distribution;
    double alpha;
    double beta;

public:
    GammaDistribution(double alpha = 1.0, double beta = 1.0, unsigned seed = std::random_device{}())
        : generator(seed), distribution(alpha, beta), alpha(alpha), beta(beta) {}

    double generate() override {
        return distribution(generator);
    }

    std::string getName() const override {
        return "Gamma Distribution";
    }

    std::string getDescription() const override {
        return "Generalizes exponential distribution";
    }

    void printParameters() const override {
        std::cout << "  Alpha (α): " << alpha << "\n";
        std::cout << "  Beta (β): " << beta << "\n";
    }
};

// Chi-Square Dağılım Modeli
class ChiSquareDistribution : public StatisticalModel {
private:
    std::mt19937 generator;
    std::chi_squared_distribution<double> distribution;
    double degrees_of_freedom;

public:
    ChiSquareDistribution(double degrees_of_freedom = 1.0, unsigned seed = std::random_device{}())
        : generator(seed), distribution(degrees_of_freedom), degrees_of_freedom(degrees_of_freedom) {}

    double generate() override {
        return distribution(generator);
    }

    std::string getName() const override {
        return "Chi-Square Distribution";
    }

    std::string getDescription() const override {
        return "Sum of squares of k independent standard normal variables";
    }

    void printParameters() const override {
        std::cout << "  Degrees of Freedom (k): " << degrees_of_freedom << "\n";
    }
};

// Student's t-Dağılım Modeli
class StudentTDistribution : public StatisticalModel {
private:
    std::mt19937 generator;
    std::student_t_distribution<double> distribution;
    double degrees_of_freedom;

public:
    StudentTDistribution(double degrees_of_freedom = 1.0, unsigned seed = std::random_device{}())
        : generator(seed), distribution(degrees_of_freedom), degrees_of_freedom(degrees_of_freedom) {}

    double generate() override {
        return distribution(generator);
    }

    std::string getName() const override {
        return "Student's t-Distribution";
    }

    std::string getDescription() const override {
        return "Used in hypothesis testing with small sample sizes";
    }

    void printParameters() const override {
        std::cout << "  Degrees of Freedom (ν): " << degrees_of_freedom << "\n";
    }
};

// Veri üretim motoru
class DataGenerator {
private:
    std::unique_ptr<StatisticalModel> model;
    std::vector<double> data;

public:
    void setModel(std::unique_ptr<StatisticalModel> new_model) {
        model = std::move(new_model);
    }

    void generateData(size_t count) {
        if (!model) {
            throw std::runtime_error("Statistical model not set!");
        }

        data.clear();
        data.reserve(count);

        for (size_t i = 0; i < count; ++i) {
            data.push_back(model->generate());
        }
    }

    const std::vector<double>& getData() const {
        return data;
    }

    void printStatistics() const {
        if (data.empty()) {
            std::cout << "No data generated yet.\n";
            return;
        }

        double sum = 0.0;
        double sum_sq = 0.0;
        double min_val = data[0];
        double max_val = data[0];

        for (double val : data) {
            sum += val;
            sum_sq += val * val;
            min_val = std::min(min_val, val);
            max_val = std::max(max_val, val);
        }

        double mean = sum / data.size();
        double variance = (sum_sq / data.size()) - (mean * mean);
        double stddev = std::sqrt(variance);

        std::cout << "\n=== Data Statistics ===\n";
        std::cout << "Count: " << data.size() << "\n";
        std::cout << std::fixed << std::setprecision(6);
        std::cout << "Mean: " << mean << "\n";
        std::cout << "Std Dev: " << stddev << "\n";
        std::cout << "Variance: " << variance << "\n";
        std::cout << "Min: " << min_val << "\n";
        std::cout << "Max: " << max_val << "\n";
    }

    void saveToFile(const std::string& filename) const {
        std::ofstream file(filename);
        if (!file) {
            throw std::runtime_error("Cannot open file: " + filename);
        }

        file << std::fixed << std::setprecision(6);
        for (double val : data) {
            file << val << "\n";
        }

        std::cout << "Data saved to: " << filename << "\n";
    }

    void printModelInfo() const {
        if (!model) {
            std::cout << "No model set.\n";
            return;
        }

        std::cout << "\n=== Statistical Model ===\n";
        std::cout << "Name: " << model->getName() << "\n";
        std::cout << "Description: " << model->getDescription() << "\n";
        std::cout << "Parameters:\n";
        model->printParameters();
    }
};

// Yardım mesajı
void printUsage(const char* program_name) {
    std::cout << "Usage: " << program_name << " [OPTIONS]\n\n";
    std::cout << "Options:\n";
    std::cout << "  --model <type>       Statistical model to use\n";
    std::cout << "  --count <n>          Number of data points to generate (default: 1000)\n";
    std::cout << "  --output <file>      Output file name (default: data.txt)\n";
    std::cout << "  --seed <n>           Random seed (default: random)\n";
    std::cout << "  --help               Show this help message\n\n";

    std::cout << "Available Models:\n";
    std::cout << "  normal <mean> <stddev>           Normal distribution\n";
    std::cout << "  uniform <min> <max>              Uniform distribution\n";
    std::cout << "  exponential <lambda>             Exponential distribution\n";
    std::cout << "  poisson <mean>                   Poisson distribution\n";
    std::cout << "  binomial <trials> <probability>  Binomial distribution\n";
    std::cout << "  gamma <alpha> <beta>             Gamma distribution\n";
    std::cout << "  chisquare <dof>                  Chi-square distribution\n";
    std::cout << "  studentt <dof>                   Student's t-distribution\n\n";

    std::cout << "Examples:\n";
    std::cout << "  " << program_name << " --model normal 0 1 --count 1000\n";
    std::cout << "  " << program_name << " --model uniform 0 100 --count 500 --output uniform_data.txt\n";
    std::cout << "  " << program_name << " --model poisson 5 --count 2000 --seed 42\n";
}

int main(int argc, char* argv[]) {
    std::string model_type;
    std::vector<double> params;
    size_t count = 1000;
    std::string output_file = "data.txt";
    unsigned seed = std::random_device{}();

    // Komut satırı argümanlarını işle
    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];

        if (arg == "--help" || arg == "-h") {
            printUsage(argv[0]);
            return 0;
        }
        else if (arg == "--model" && i + 1 < argc) {
            model_type = argv[++i];
            // Model parametrelerini oku
            while (i + 1 < argc && argv[i + 1][0] != '-') {
                try {
                    params.push_back(std::stod(argv[++i]));
                } catch (...) {
                    break;
                }
            }
        }
        else if (arg == "--count" && i + 1 < argc) {
            count = std::stoull(argv[++i]);
        }
        else if (arg == "--output" && i + 1 < argc) {
            output_file = argv[++i];
        }
        else if (arg == "--seed" && i + 1 < argc) {
            seed = std::stoul(argv[++i]);
        }
    }

    if (model_type.empty()) {
        std::cerr << "Error: Model type must be specified!\n\n";
        printUsage(argv[0]);
        return 1;
    }

    try {
        DataGenerator generator;
        std::unique_ptr<StatisticalModel> model;

        // Model seçimi ve parametrelerin uygulanması
        if (model_type == "normal") {
            double mean = params.size() > 0 ? params[0] : 0.0;
            double stddev = params.size() > 1 ? params[1] : 1.0;
            model = std::make_unique<NormalDistribution>(mean, stddev, seed);
        }
        else if (model_type == "uniform") {
            double min_val = params.size() > 0 ? params[0] : 0.0;
            double max_val = params.size() > 1 ? params[1] : 1.0;
            model = std::make_unique<UniformDistribution>(min_val, max_val, seed);
        }
        else if (model_type == "exponential") {
            double lambda = params.size() > 0 ? params[0] : 1.0;
            model = std::make_unique<ExponentialDistribution>(lambda, seed);
        }
        else if (model_type == "poisson") {
            double mean = params.size() > 0 ? params[0] : 1.0;
            model = std::make_unique<PoissonDistribution>(mean, seed);
        }
        else if (model_type == "binomial") {
            int trials = params.size() > 0 ? static_cast<int>(params[0]) : 10;
            double prob = params.size() > 1 ? params[1] : 0.5;
            model = std::make_unique<BinomialDistribution>(trials, prob, seed);
        }
        else if (model_type == "gamma") {
            double alpha = params.size() > 0 ? params[0] : 1.0;
            double beta = params.size() > 1 ? params[1] : 1.0;
            model = std::make_unique<GammaDistribution>(alpha, beta, seed);
        }
        else if (model_type == "chisquare") {
            double dof = params.size() > 0 ? params[0] : 1.0;
            model = std::make_unique<ChiSquareDistribution>(dof, seed);
        }
        else if (model_type == "studentt") {
            double dof = params.size() > 0 ? params[0] : 1.0;
            model = std::make_unique<StudentTDistribution>(dof, seed);
        }
        else {
            std::cerr << "Error: Unknown model type: " << model_type << "\n";
            return 1;
        }

        generator.setModel(std::move(model));
        generator.printModelInfo();

        std::cout << "\nGenerating " << count << " data points...\n";
        generator.generateData(count);

        generator.printStatistics();
        generator.saveToFile(output_file);

        std::cout << "\nSuccess!\n";

    } catch (const std::exception& e) {
        std::cerr << "Error: " << e.what() << "\n";
        return 1;
    }

    return 0;
}
