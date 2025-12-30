import Foundation

// MARK: - Question Bank
class QuestionBank {

    private var questions: [DMAICLevel: [Question]] = [:]

    init() {
        loadQuestions()
    }

    // MARK: - Question Access
    func getQuestion(for level: DMAICLevel) -> Question {
        guard let levelQuestions = questions[level], !levelQuestions.isEmpty else {
            return createFallbackQuestion(for: level)
        }
        return levelQuestions.randomElement() ?? createFallbackQuestion(for: level)
    }

    func getQuestions(for level: DMAICLevel, count: Int) -> [Question] {
        guard let levelQuestions = questions[level] else {
            return [createFallbackQuestion(for: level)]
        }
        return Array(levelQuestions.shuffled().prefix(count))
    }

    private func createFallbackQuestion(for level: DMAICLevel) -> Question {
        Question(
            text: "What does \(level.name) stand for in DMAIC?",
            correctAnswer: level.name,
            wrongAnswers: DMAICLevel.allCases.filter { $0 != level }.map { $0.name },
            level: level,
            difficulty: .easy
        )
    }

    // MARK: - Load Questions
    private func loadQuestions() {
        loadDefineQuestions()
        loadMeasureQuestions()
        loadAnalyzeQuestions()
        loadImproveQuestions()
        loadControlQuestions()
    }

    // MARK: - Define Phase Questions
    private func loadDefineQuestions() {
        questions[.define] = [
            Question(
                text: "What document formally authorizes a Six Sigma project?",
                correctAnswer: "Project Charter",
                wrongAnswers: ["Business Plan", "SOW", "Budget Report"],
                level: .define,
                difficulty: .easy,
                explanation: "A Project Charter defines the project scope, goals, and team."
            ),
            Question(
                text: "What does VOC stand for?",
                correctAnswer: "Voice of Customer",
                wrongAnswers: ["Value of Cost", "Variation of Control", "Volume of Changes"],
                level: .define,
                difficulty: .easy
            ),
            Question(
                text: "What tool maps Suppliers, Inputs, Process, Outputs, and Customers?",
                correctAnswer: "SIPOC",
                wrongAnswers: ["FMEA", "Pareto", "Histogram"],
                level: .define,
                difficulty: .medium
            ),
            Question(
                text: "What does CTQ stand for?",
                correctAnswer: "Critical to Quality",
                wrongAnswers: ["Cost to Quality", "Control the Queue", "Customer Total Quality"],
                level: .define,
                difficulty: .easy
            ),
            Question(
                text: "Who is the primary sponsor of a Six Sigma project?",
                correctAnswer: "Champion",
                wrongAnswers: ["Black Belt", "Green Belt", "Team Lead"],
                level: .define,
                difficulty: .medium
            ),
            Question(
                text: "What defines the boundaries of a project?",
                correctAnswer: "Scope",
                wrongAnswers: ["Budget", "Timeline", "Resources"],
                level: .define,
                difficulty: .easy
            ),
            Question(
                text: "What tool helps identify stakeholder expectations?",
                correctAnswer: "VOC Analysis",
                wrongAnswers: ["ANOVA", "Regression", "DOE"],
                level: .define,
                difficulty: .medium
            ),
            Question(
                text: "SMART goals are Specific, Measurable, Achievable, Relevant, and...?",
                correctAnswer: "Time-bound",
                wrongAnswers: ["Tangible", "Tested", "Trackable"],
                level: .define,
                difficulty: .easy
            ),
            Question(
                text: "What is the first step in the DMAIC methodology?",
                correctAnswer: "Define",
                wrongAnswers: ["Measure", "Analyze", "Design"],
                level: .define,
                difficulty: .easy
            ),
            Question(
                text: "Which role typically leads Green Belt projects?",
                correctAnswer: "Green Belt",
                wrongAnswers: ["Black Belt", "Champion", "Master Black Belt"],
                level: .define,
                difficulty: .medium
            ),
            Question(
                text: "What does a Problem Statement describe?",
                correctAnswer: "Current state gap",
                wrongAnswers: ["Solution approach", "Budget needs", "Team structure"],
                level: .define,
                difficulty: .medium
            ),
            Question(
                text: "What is the purpose of a Stakeholder Analysis?",
                correctAnswer: "Identify key players",
                wrongAnswers: ["Calculate costs", "Measure defects", "Design solutions"],
                level: .define,
                difficulty: .medium
            )
        ]
    }

    // MARK: - Measure Phase Questions
    private func loadMeasureQuestions() {
        questions[.measure] = [
            Question(
                text: "What metric represents defects per million opportunities?",
                correctAnswer: "DPMO",
                wrongAnswers: ["DPU", "RTY", "PPM"],
                level: .measure,
                difficulty: .medium
            ),
            Question(
                text: "What does MSA stand for?",
                correctAnswer: "Measurement System Analysis",
                wrongAnswers: ["Mean Statistical Average", "Metric Standard Assessment", "Multiple Sample Analysis"],
                level: .measure,
                difficulty: .medium
            ),
            Question(
                text: "What chart shows variation over time?",
                correctAnswer: "Run Chart",
                wrongAnswers: ["Pie Chart", "Bar Chart", "Scatter Plot"],
                level: .measure,
                difficulty: .easy
            ),
            Question(
                text: "What is a baseline measurement?",
                correctAnswer: "Current performance",
                wrongAnswers: ["Target goal", "Improvement amount", "Best practice"],
                level: .measure,
                difficulty: .easy
            ),
            Question(
                text: "Gage R&R measures what?",
                correctAnswer: "Measurement variation",
                wrongAnswers: ["Process speed", "Defect rate", "Customer satisfaction"],
                level: .measure,
                difficulty: .hard
            ),
            Question(
                text: "What percentage is acceptable for Gage R&R?",
                correctAnswer: "Less than 10%",
                wrongAnswers: ["Less than 50%", "Greater than 30%", "Exactly 20%"],
                level: .measure,
                difficulty: .hard
            ),
            Question(
                text: "What type of data has only two outcomes?",
                correctAnswer: "Attribute data",
                wrongAnswers: ["Continuous data", "Variable data", "Discrete data"],
                level: .measure,
                difficulty: .medium
            ),
            Question(
                text: "What is the formula for Sigma Level from DPMO?",
                correctAnswer: "Normsinv(1-DPMO/1000000)+1.5",
                wrongAnswers: ["DPMO/1000000", "1-DPMO", "Log(DPMO)"],
                level: .measure,
                difficulty: .hard
            ),
            Question(
                text: "How many defects per million is 6 Sigma?",
                correctAnswer: "3.4",
                wrongAnswers: ["34", "340", "3400"],
                level: .measure,
                difficulty: .medium
            ),
            Question(
                text: "What shows the frequency distribution of data?",
                correctAnswer: "Histogram",
                wrongAnswers: ["Pareto Chart", "Control Chart", "Box Plot"],
                level: .measure,
                difficulty: .easy
            ),
            Question(
                text: "What tool visualizes a process step by step?",
                correctAnswer: "Process Map",
                wrongAnswers: ["SIPOC", "CTQ Tree", "Affinity Diagram"],
                level: .measure,
                difficulty: .easy
            ),
            Question(
                text: "What does Y=f(x) represent?",
                correctAnswer: "Output is function of inputs",
                wrongAnswers: ["Yield equals fix", "Year over year", "Yes or no factors"],
                level: .measure,
                difficulty: .medium
            )
        ]
    }

    // MARK: - Analyze Phase Questions
    private func loadAnalyzeQuestions() {
        questions[.analyze] = [
            Question(
                text: "What tool asks 'Why?' five times?",
                correctAnswer: "5 Whys",
                wrongAnswers: ["5S", "5M", "5P"],
                level: .analyze,
                difficulty: .easy
            ),
            Question(
                text: "What is another name for a Fishbone Diagram?",
                correctAnswer: "Ishikawa Diagram",
                wrongAnswers: ["Pareto Diagram", "Scatter Diagram", "Flow Diagram"],
                level: .analyze,
                difficulty: .medium
            ),
            Question(
                text: "The Pareto Principle states that what % of effects come from what % of causes?",
                correctAnswer: "80/20",
                wrongAnswers: ["50/50", "70/30", "90/10"],
                level: .analyze,
                difficulty: .easy
            ),
            Question(
                text: "What statistical test compares means of two groups?",
                correctAnswer: "t-test",
                wrongAnswers: ["Chi-square", "ANOVA", "Regression"],
                level: .analyze,
                difficulty: .medium
            ),
            Question(
                text: "What does ANOVA analyze?",
                correctAnswer: "Variance between groups",
                wrongAnswers: ["Average only", "Nominal data", "One variable"],
                level: .analyze,
                difficulty: .hard
            ),
            Question(
                text: "What is a null hypothesis?",
                correctAnswer: "No difference exists",
                wrongAnswers: ["Difference exists", "Data is null", "Hypothesis is void"],
                level: .analyze,
                difficulty: .medium
            ),
            Question(
                text: "What p-value indicates statistical significance?",
                correctAnswer: "Less than 0.05",
                wrongAnswers: ["Greater than 0.05", "Equal to 1", "Less than 1"],
                level: .analyze,
                difficulty: .medium
            ),
            Question(
                text: "What tool shows relationship between two variables?",
                correctAnswer: "Scatter Plot",
                wrongAnswers: ["Histogram", "Pareto", "Control Chart"],
                level: .analyze,
                difficulty: .easy
            ),
            Question(
                text: "What does R-squared measure?",
                correctAnswer: "Variation explained",
                wrongAnswers: ["Mean value", "Standard deviation", "Sample size"],
                level: .analyze,
                difficulty: .hard
            ),
            Question(
                text: "Correlation coefficient ranges from?",
                correctAnswer: "-1 to +1",
                wrongAnswers: ["0 to 1", "0 to 100", "-100 to +100"],
                level: .analyze,
                difficulty: .medium
            ),
            Question(
                text: "What are the 6Ms in a Fishbone Diagram?",
                correctAnswer: "Man, Machine, Method, Material, Measurement, Mother Nature",
                wrongAnswers: ["Mean, Median, Mode", "Marketing, Money, Management", "Monthly, Metric, Model"],
                level: .analyze,
                difficulty: .hard
            ),
            Question(
                text: "What type of waste is unnecessary movement?",
                correctAnswer: "Motion",
                wrongAnswers: ["Transport", "Waiting", "Processing"],
                level: .analyze,
                difficulty: .easy
            )
        ]
    }

    // MARK: - Improve Phase Questions
    private func loadImproveQuestions() {
        questions[.improve] = [
            Question(
                text: "What does DOE stand for?",
                correctAnswer: "Design of Experiments",
                wrongAnswers: ["Department of Engineering", "Data Output Evaluation", "Define Optimize Execute"],
                level: .improve,
                difficulty: .easy
            ),
            Question(
                text: "What is a pilot test?",
                correctAnswer: "Small-scale trial",
                wrongAnswers: ["Final implementation", "Risk assessment", "Data collection"],
                level: .improve,
                difficulty: .easy
            ),
            Question(
                text: "What does FMEA analyze?",
                correctAnswer: "Failure modes and effects",
                wrongAnswers: ["Financial metrics", "Future market analysis", "Feedback mechanisms"],
                level: .improve,
                difficulty: .medium
            ),
            Question(
                text: "In FMEA, what three factors determine RPN?",
                correctAnswer: "Severity, Occurrence, Detection",
                wrongAnswers: ["Speed, Quality, Cost", "Size, Order, Duration", "Sample, Output, Data"],
                level: .improve,
                difficulty: .medium
            ),
            Question(
                text: "What is Poka-Yoke?",
                correctAnswer: "Mistake-proofing",
                wrongAnswers: ["Quality checking", "Process mapping", "Cost reduction"],
                level: .improve,
                difficulty: .medium
            ),
            Question(
                text: "What brainstorming tool groups ideas by themes?",
                correctAnswer: "Affinity Diagram",
                wrongAnswers: ["Fishbone Diagram", "Tree Diagram", "Matrix Diagram"],
                level: .improve,
                difficulty: .medium
            ),
            Question(
                text: "What is Kaizen?",
                correctAnswer: "Continuous improvement",
                wrongAnswers: ["Major overhaul", "Cost cutting", "Staff training"],
                level: .improve,
                difficulty: .easy
            ),
            Question(
                text: "What does 5S stand for?",
                correctAnswer: "Sort, Set, Shine, Standardize, Sustain",
                wrongAnswers: ["Safety, Speed, Service", "Sample, Study, Solve", "Start, Stop, Streamline"],
                level: .improve,
                difficulty: .medium
            ),
            Question(
                text: "What is a Kanban system?",
                correctAnswer: "Visual workflow management",
                wrongAnswers: ["Statistical analysis", "Quality inspection", "Employee training"],
                level: .improve,
                difficulty: .medium
            ),
            Question(
                text: "What does JIT manufacturing mean?",
                correctAnswer: "Just In Time",
                wrongAnswers: ["Join In Together", "Job Improvement Team", "Joint Initiative Task"],
                level: .improve,
                difficulty: .easy
            ),
            Question(
                text: "What is the goal of waste elimination?",
                correctAnswer: "Improve efficiency",
                wrongAnswers: ["Reduce staff", "Increase inventory", "Add inspections"],
                level: .improve,
                difficulty: .easy
            ),
            Question(
                text: "What is TIMWOOD?",
                correctAnswer: "7 types of waste",
                wrongAnswers: ["Quality standard", "Safety protocol", "Training method"],
                level: .improve,
                difficulty: .medium
            )
        ]
    }

    // MARK: - Control Phase Questions
    private func loadControlQuestions() {
        questions[.control] = [
            Question(
                text: "What chart monitors process stability?",
                correctAnswer: "Control Chart",
                wrongAnswers: ["Run Chart", "Pareto Chart", "Pie Chart"],
                level: .control,
                difficulty: .easy
            ),
            Question(
                text: "What do UCL and LCL represent?",
                correctAnswer: "Control Limits",
                wrongAnswers: ["Specification Limits", "Target Values", "Average Values"],
                level: .control,
                difficulty: .medium
            ),
            Question(
                text: "What is Cp?",
                correctAnswer: "Process Capability Index",
                wrongAnswers: ["Control Point", "Cost Per unit", "Customer Priority"],
                level: .control,
                difficulty: .medium
            ),
            Question(
                text: "What Cp value indicates a capable process?",
                correctAnswer: "Greater than 1.33",
                wrongAnswers: ["Less than 1", "Equal to 0", "Greater than 10"],
                level: .control,
                difficulty: .hard
            ),
            Question(
                text: "What is the difference between Cp and Cpk?",
                correctAnswer: "Cpk considers centering",
                wrongAnswers: ["No difference", "Cp is newer", "Cpk is simpler"],
                level: .control,
                difficulty: .hard
            ),
            Question(
                text: "What documents standard procedures?",
                correctAnswer: "SOP",
                wrongAnswers: ["FMEA", "SIPOC", "DOE"],
                level: .control,
                difficulty: .easy
            ),
            Question(
                text: "What is a Control Plan?",
                correctAnswer: "Document for sustaining improvements",
                wrongAnswers: ["Budget document", "Training manual", "Marketing plan"],
                level: .control,
                difficulty: .medium
            ),
            Question(
                text: "What is visual management?",
                correctAnswer: "Display of key information",
                wrongAnswers: ["Video conferencing", "Graphics design", "Photo documentation"],
                level: .control,
                difficulty: .easy
            ),
            Question(
                text: "What triggers an out-of-control signal?",
                correctAnswer: "Point beyond control limits",
                wrongAnswers: ["Any data point", "High volume", "Customer complaint"],
                level: .control,
                difficulty: .medium
            ),
            Question(
                text: "What is the Western Electric Rule for trends?",
                correctAnswer: "8 consecutive points on one side",
                wrongAnswers: ["3 points anywhere", "1 point beyond limits", "5 random points"],
                level: .control,
                difficulty: .hard
            ),
            Question(
                text: "What is Statistical Process Control (SPC)?",
                correctAnswer: "Use of statistics to monitor process",
                wrongAnswers: ["Software program", "Training method", "Cost analysis"],
                level: .control,
                difficulty: .medium
            ),
            Question(
                text: "What ensures improvements are sustained?",
                correctAnswer: "Standardization",
                wrongAnswers: ["More projects", "Budget increase", "New equipment"],
                level: .control,
                difficulty: .easy
            )
        ]
    }
}
