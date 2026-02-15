import Foundation

/// Generates step-by-step building instructions based on the user's available
/// LEGO inventory and their build description.
///
/// In a production app, this would call an AI/LLM API to generate intelligent
/// instructions. The current implementation uses a rule-based template system
/// to demonstrate the full pipeline.
actor BuildInstructionService {

    struct BuildResult {
        let steps: [BuildStep]
        let difficulty: Difficulty
        let estimatedPieceCount: Int
        let warnings: [String]
    }

    /// Generate building instructions for a described creation using available pieces.
    func generateInstructions(
        description: String,
        availablePieces: [LegoPiece]
    ) async -> BuildResult {
        // Simulate generation time
        try? await Task.sleep(for: .seconds(1.5))

        let template = selectTemplate(for: description)
        let steps = generateSteps(template: template, availablePieces: availablePieces)
        let warnings = checkPieceAvailability(steps: steps, availablePieces: availablePieces)

        return BuildResult(
            steps: steps,
            difficulty: template.difficulty,
            estimatedPieceCount: steps.reduce(0) { $0 + $1.piecesNeeded.reduce(0) { $0 + $1.quantity } },
            warnings: warnings
        )
    }

    // MARK: - Templates

    private struct BuildTemplate {
        let name: String
        let difficulty: Difficulty
        let stepTemplates: [(title: String, instruction: String, pieces: [(String, String, Int)])]
    }

    private func selectTemplate(for description: String) -> BuildTemplate {
        let lowered = description.lowercased()

        if lowered.contains("house") || lowered.contains("home") || lowered.contains("building") {
            return houseTemplate
        } else if lowered.contains("car") || lowered.contains("vehicle") || lowered.contains("truck") {
            return carTemplate
        } else if lowered.contains("tower") || lowered.contains("castle") || lowered.contains("fort") {
            return towerTemplate
        } else if lowered.contains("bridge") {
            return bridgeTemplate
        } else if lowered.contains("robot") || lowered.contains("mech") {
            return robotTemplate
        } else if lowered.contains("plane") || lowered.contains("airplane") || lowered.contains("aircraft") {
            return airplaneTemplate
        } else if lowered.contains("boat") || lowered.contains("ship") {
            return boatTemplate
        } else if lowered.contains("animal") || lowered.contains("dog") || lowered.contains("cat") {
            return animalTemplate
        } else {
            return genericTemplate(description: description)
        }
    }

    // MARK: - Template Definitions

    private var houseTemplate: BuildTemplate {
        BuildTemplate(name: "House", difficulty: .medium, stepTemplates: [
            ("Build the Foundation",
             "Start by creating a flat base. Lay out plates in a rectangular shape, approximately 8x10 studs. Make sure all plates are firmly connected.",
             [("Plate 2x6", "Green", 4), ("Plate 2x4", "Green", 2)]),
            ("Construct the Floor",
             "Cover the foundation with tiles or plates for a smooth floor. Leave the edges open for walls.",
             [("Tile 1x2", "Tan", 8), ("Plate 2x4", "Tan", 4)]),
            ("Build the Back Wall",
             "Stack bricks 6-8 rows high across the back. Use alternating patterns for strength.",
             [("Brick 2x4", "Red", 6), ("Brick 2x2", "Red", 4)]),
            ("Build the Side Walls",
             "Construct both side walls, leaving gaps for windows. Match the back wall height.",
             [("Brick 2x4", "Red", 8), ("Brick 1x2", "Red", 4)]),
            ("Add Windows",
             "Insert window pieces into the gaps in the side walls. Center them and keep them level.",
             [("Window 1x2x2", "White", 2)]),
            ("Build the Front Wall with Door",
             "Create the front wall with a door opening in the center.",
             [("Brick 2x4", "Red", 4), ("Door 1x4x6", "Brown", 1)]),
            ("Construct the Roof",
             "Place slope pieces along both sides angling inward to form the roof peak.",
             [("Slope 2x2", "Blue", 8), ("Plate 2x4", "Blue", 2)]),
            ("Complete the Roof Peak",
             "Add ridge pieces along the top and fill any gaps with tiles.",
             [("Slope 2x2", "Blue", 4), ("Tile 1x2", "Blue", 4)]),
            ("Add Finishing Touches",
             "Add a chimney, decorative elements, or a garden. Place on a green base plate.",
             [("Brick 1x2", "Gray", 4), ("Plate 1x2", "Green", 2)])
        ])
    }

    private var carTemplate: BuildTemplate {
        BuildTemplate(name: "Car", difficulty: .easy, stepTemplates: [
            ("Build the Chassis",
             "Start with a flat plate as the car base, about 4x12 studs long.",
             [("Plate 2x6", "Black", 2), ("Plate 2x4", "Black", 1)]),
            ("Add the Wheel Wells",
             "Attach wheel arch bricks at each corner, evenly spaced.",
             [("Brick 2x2", "Black", 4)]),
            ("Attach the Wheels",
             "Snap wheel assemblies into each well. Ensure all four sit flat.",
             [("Wheel 2x2", "Black", 4)]),
            ("Build the Lower Body",
             "Build up the body around the chassis, leaving the top open for the cabin.",
             [("Brick 2x4", "Red", 4), ("Brick 1x2", "Red", 4)]),
            ("Create the Cabin",
             "Add windshield and side windows. Build up the sides of the passenger area.",
             [("Brick 2x2", "Red", 2), ("Plate 1x2", "Red", 2)]),
            ("Add Hood and Trunk",
             "Build the front hood using slopes for an aerodynamic look. Add a flat trunk at the back.",
             [("Slope 2x2", "Red", 2), ("Tile 1x2", "Red", 2)]),
            ("Finishing Touches",
             "Add headlights, taillights, and trim details using small colored pieces.",
             [("Tile 1x1", "Yellow", 2), ("Tile 1x1", "Red", 2)])
        ])
    }

    private var towerTemplate: BuildTemplate {
        BuildTemplate(name: "Tower", difficulty: .hard, stepTemplates: [
            ("Lay the Tower Base",
             "Create a strong square foundation using large plates. Use an 8x8 stud area.",
             [("Plate 2x6", "Gray", 4), ("Plate 2x4", "Gray", 4)]),
            ("Build Ground Floor Walls",
             "Construct walls 4 bricks high. Leave one side open for an entrance arch.",
             [("Brick 2x4", "Gray", 8), ("Brick 1x2", "Gray", 4)]),
            ("Add First Floor",
             "Place plates across the top of the walls to create a ceiling/floor.",
             [("Plate 2x6", "Gray", 2), ("Plate 2x4", "Gray", 2)]),
            ("Build the Second Level",
             "Continue walls upward another 4 bricks. Add narrow window slits on each side.",
             [("Brick 2x4", "Gray", 8), ("Brick 1x2", "Gray", 4)]),
            ("Narrow the Tower",
             "Step the walls inward by one stud on each side for the tapering effect.",
             [("Brick 2x4", "Dark Gray", 4), ("Brick 1x2", "Dark Gray", 4)]),
            ("Build Upper Level",
             "Continue upward with narrowed walls. Add more window openings.",
             [("Brick 2x4", "Dark Gray", 6), ("Brick 1x2", "Dark Gray", 2)]),
            ("Create Battlements",
             "Add crenellations around the top — alternate brick and gap.",
             [("Brick 1x2", "Gray", 8), ("Tile 1x2", "Gray", 4)]),
            ("Add Cone Roof",
             "Build a pyramid roof using slopes, starting wide and working to a point.",
             [("Slope 2x2", "Dark Red", 8)]),
            ("Final Details",
             "Add a flag at the top and torch holders on the walls.",
             [("Tile 1x1", "Yellow", 4)])
        ])
    }

    private var bridgeTemplate: BuildTemplate {
        BuildTemplate(name: "Bridge", difficulty: .medium, stepTemplates: [
            ("Build Support Pillars",
             "Create two tall columns, 8 bricks high in a 2x2 pattern.",
             [("Brick 2x2", "Gray", 16)]),
            ("Create Bridge Deck",
             "Lay long plates across the top of the pillars for the road surface.",
             [("Plate 2x6", "Gray", 4), ("Plate 2x4", "Gray", 2)]),
            ("Add Road Surface",
             "Cover the base with tiles for a smooth driving surface.",
             [("Tile 1x2", "Dark Gray", 10)]),
            ("Build Side Rails",
             "Add safety railings along both sides using thin plates and small bricks.",
             [("Plate 1x2", "White", 8), ("Brick 1x1", "White", 8)]),
            ("Add Arch Supports",
             "Build arches underneath between the pillars for structural detail.",
             [("Brick 1x2", "Gray", 4)]),
            ("Finishing Touches",
             "Add road markings with colored tiles and decorative elements on the pillars.",
             [("Tile 1x1", "Yellow", 4), ("Tile 1x1", "White", 4)])
        ])
    }

    private var robotTemplate: BuildTemplate {
        BuildTemplate(name: "Robot", difficulty: .hard, stepTemplates: [
            ("Build the Torso",
             "Create the robot's central body — roughly 4x4 studs and 5 bricks tall.",
             [("Brick 2x4", "Light Gray", 4), ("Brick 2x2", "Light Gray", 3)]),
            ("Build the Legs",
             "Create two 2x2 columns, each 5 bricks tall. Attach under the torso.",
             [("Brick 2x2", "Dark Gray", 10)]),
            ("Add Feet",
             "Build wide, flat feet extending forward from each leg.",
             [("Plate 2x4", "Dark Gray", 2)]),
            ("Build the Arms",
             "Create articulated arms with upper and lower sections connected by hinges.",
             [("Brick 1x2", "Light Gray", 4), ("Brick 1x1", "Light Gray", 2)]),
            ("Add Hands",
             "Build simple clamp hands using clip pieces. Attach to arm ends.",
             [("Plate 1x2", "Gray", 2)]),
            ("Construct the Head",
             "Build a cube head about 3x3 studs. Leave the front face ready for details.",
             [("Brick 2x2", "Light Gray", 3), ("Plate 2x2", "Light Gray", 1)]),
            ("Add Face Details",
             "Add eyes using transparent pieces and a mouth grill using tiles.",
             [("Tile 1x1", "Red", 2), ("Tile 1x2", "Dark Gray", 1)]),
            ("Chest Details and Antenna",
             "Decorate the torso with colored tiles for control panels. Add an antenna.",
             [("Tile 1x2", "Blue", 2), ("Tile 1x1", "Red", 1)]),
            ("Final Assembly",
             "Ensure all parts are firm. Adjust arms and legs for a dynamic pose. Check balance.",
             [("Tile 1x1", "Yellow", 2)])
        ])
    }

    private var airplaneTemplate: BuildTemplate {
        BuildTemplate(name: "Airplane", difficulty: .medium, stepTemplates: [
            ("Build Fuselage Base",
             "Create a long, narrow body using two 2x6 plates as the spine.",
             [("Plate 2x6", "White", 2), ("Plate 2x4", "White", 1)]),
            ("Build Up Fuselage",
             "Stack bricks along the base — 2 studs wide, 3-4 bricks tall.",
             [("Brick 2x4", "White", 4), ("Brick 2x2", "White", 2)]),
            ("Create the Nose",
             "Taper the front using slope pieces.",
             [("Slope 2x2", "White", 2), ("Slope 1x2", "White", 1)]),
            ("Build the Wings",
             "Create two flat wings extending from the middle, about 6 studs long each.",
             [("Plate 2x6", "White", 2), ("Plate 1x4", "White", 2)]),
            ("Add Tail Section",
             "Build the vertical tail fin and horizontal stabilizers at the rear.",
             [("Plate 1x4", "White", 1), ("Plate 1x2", "White", 2)]),
            ("Add Landing Gear",
             "Attach small wheel assemblies — two under wings, one under the nose.",
             [("Plate 1x2", "Gray", 3)]),
            ("Add Details",
             "Add engine pods under the wings, window details, and color accents on the tail.",
             [("Tile 1x1", "Blue", 4), ("Tile 1x2", "Blue", 2)])
        ])
    }

    private var boatTemplate: BuildTemplate {
        BuildTemplate(name: "Boat", difficulty: .medium, stepTemplates: [
            ("Build the Hull",
             "Create the bottom of the boat — wider in the middle, narrower at the ends.",
             [("Plate 2x6", "Dark Blue", 3), ("Plate 2x4", "Dark Blue", 2)]),
            ("Build Hull Sides",
             "Raise walls along both sides. Use slopes at the bow for a pointed shape.",
             [("Brick 2x4", "White", 4), ("Slope 2x2", "White", 2), ("Brick 1x2", "White", 4)]),
            ("Create the Deck",
             "Place plates across the hull top for a flat deck.",
             [("Plate 2x6", "Tan", 2), ("Plate 2x4", "Tan", 2)]),
            ("Build the Cabin",
             "Construct a small cabin in the middle with windows on the sides.",
             [("Brick 2x2", "White", 4), ("Plate 2x4", "White", 1)]),
            ("Add Cabin Roof",
             "Top the cabin with a flat roof. Add a railing for a lookout.",
             [("Plate 2x4", "White", 1), ("Plate 1x2", "Gray", 4)]),
            ("Add Mast or Smokestack",
             "Build a tall mast or smokestack above the cabin.",
             [("Brick 1x1", "Gray", 4), ("Plate 1x2", "Red", 1)]),
            ("Finishing Details",
             "Add nautical details. Place on a blue base plate for a water effect.",
             [("Tile 1x1", "Red", 2)])
        ])
    }

    private var animalTemplate: BuildTemplate {
        BuildTemplate(name: "Animal", difficulty: .easy, stepTemplates: [
            ("Build the Body",
             "Create the main body — roughly 4 studs wide and 6 studs long.",
             [("Brick 2x4", "White", 3), ("Brick 2x2", "White", 2)]),
            ("Add Legs",
             "Attach four short columns underneath, each 2-3 bricks tall.",
             [("Brick 1x1", "White", 8), ("Brick 1x2", "White", 4)]),
            ("Build the Head",
             "Create a smaller block for the head and attach to the front of the body.",
             [("Brick 2x2", "White", 2), ("Slope 1x2", "White", 1)]),
            ("Add the Tail",
             "Attach a thin tail to the back using small plates or bricks.",
             [("Plate 1x2", "White", 1), ("Brick 1x1", "White", 1)]),
            ("Add Eyes and Nose",
             "Use small round tiles for the eyes and a colored piece for the nose.",
             [("Tile 1x1", "Black", 2), ("Tile 1x1", "Pink", 1)]),
            ("Finishing Touches",
             "Add ears using slope pieces on top of the head. Adjust legs for balance.",
             [("Slope 1x1", "White", 2)])
        ])
    }

    private func genericTemplate(description: String) -> BuildTemplate {
        BuildTemplate(name: "Custom Creation", difficulty: .medium, stepTemplates: [
            ("Gather Foundation Pieces",
             "Select large flat plates for a stable base to support your \"\(description)\" creation.",
             [("Plate 2x6", "Any", 2), ("Plate 2x4", "Any", 2)]),
            ("Build the Base Layer",
             "Connect your foundation plates into a solid base. Make sure all connections are firm.",
             [("Plate 2x4", "Any", 4)]),
            ("Start the Main Structure",
             "Build upward from the base using standard bricks to create the core shape.",
             [("Brick 2x4", "Any", 6), ("Brick 2x2", "Any", 4)]),
            ("Add Height and Shape",
             "Continue upward, shaping your creation with slopes and varied brick sizes.",
             [("Brick 2x4", "Any", 4), ("Slope 2x2", "Any", 4), ("Brick 1x2", "Any", 4)]),
            ("Refine the Shape",
             "Step back and look at the overall silhouette. Add or remove bricks to refine.",
             [("Brick 1x2", "Any", 4), ("Tile 1x2", "Any", 4)]),
            ("Add Structural Details",
             "Add arches, windows, or textured surfaces for realism.",
             [("Brick 1x1", "Any", 4), ("Tile 1x1", "Any", 4)]),
            ("Color Accents",
             "Add contrasting colors for visual interest with small colored pieces.",
             [("Tile 1x1", "Any", 6), ("Plate 1x2", "Any", 2)]),
            ("Final Touches and Stability Check",
             "Press down firmly on all connections. Add final decorative details.",
             [("Tile 1x2", "Any", 2)])
        ])
    }

    // MARK: - Step Generation

    private func generateSteps(template: BuildTemplate, availablePieces: [LegoPiece]) -> [BuildStep] {
        template.stepTemplates.enumerated().map { index, tmpl in
            let requirements = tmpl.pieces.map { req in
                let isAvailable = availablePieces.contains { piece in
                    piece.name.localizedCaseInsensitiveContains(req.0.components(separatedBy: " ").first ?? "") &&
                    (req.1 == "Any" || piece.color.localizedCaseInsensitiveContains(req.1)) &&
                    piece.quantity >= req.2
                }
                return PieceRequirement(
                    pieceName: req.0,
                    color: req.1,
                    quantity: req.2,
                    isAvailable: isAvailable
                )
            }

            return BuildStep(
                stepNumber: index + 1,
                title: tmpl.title,
                instruction: tmpl.instruction,
                piecesNeeded: requirements,
                tips: tipForStep(index)
            )
        }
    }

    private func tipForStep(_ index: Int) -> String {
        let tips = [
            "Take your time — a solid foundation makes everything easier.",
            "Press each brick down firmly until you hear a click.",
            "If a piece doesn't fit, don't force it. Check the orientation.",
            "Count the studs to make sure pieces are aligned correctly.",
            "Use a brick separator tool if you need to remove a piece.",
            "Work on a flat surface for the most stable build.",
            "Sort your pieces by color before starting — it helps a lot.",
            "Missing a piece? Try a similar size in a different color.",
            "Step back occasionally to check the overall shape.",
            "Almost there! Double-check that everything is firmly connected."
        ]
        return tips[index % tips.count]
    }

    // MARK: - Availability Check

    private func checkPieceAvailability(steps: [BuildStep], availablePieces: [LegoPiece]) -> [String] {
        var warnings: [String] = []

        if availablePieces.isEmpty {
            warnings.append("No pieces scanned yet. Scan your LEGO pieces first to check availability.")
            return warnings
        }

        var totalNeeded: [String: Int] = [:]
        for step in steps {
            for req in step.piecesNeeded where !req.isAvailable {
                let key = "\(req.pieceName) (\(req.color))"
                totalNeeded[key, default: 0] += req.quantity
            }
        }

        for (piece, quantity) in totalNeeded {
            warnings.append("You may need: \(quantity)x \(piece)")
        }

        return warnings
    }
}
