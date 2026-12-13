package types;

    typedef enum logic [2:0] {
        EMPTY = 3'd0,
        CAR = 3'd1,
        BIKE = 3'd2,
        PED = 3'd3,
        BUS = 3'd4,
        EMERGENCY = 3'd5
    } Entity_T;

    typedef struct packed {
        int CAR;
        int BIKE;
        int PEDESTRIAN;
        int BUS;
    } Weight_T;

    typedef enum logic [1:0] { Left, Right, Bike, Crosswalk } Lane_T;

    typedef enum logic [1:0] { NORTH, EAST, SOUTH, WEST } Direction_T;

    typedef enum logic [1:0] {
        // We use this enum for both traffic and ped signals; For peds, Green = White walking, Yellow = Flashing Countdown, Red = Don't Walk
        RED,
        YELLOW,
        GREEN
    } Signal_T;

    // Every lane gets it's own sensor, so we have a 4x4 matrix (N, E, S, W)(Left, Right, Bike, Crosswalk)
    // These sensors mimic an object-detection camera mounted alongside each signal head that counts the number of entities waiting to cross
    // the intersection. In this mimic, the "cameras" are pre-configured to know the lane boundries, and thus gives us per-lane sensors.

    typedef struct packed {
        // Always 0 in lanes 3 & 4 (Bike Lane & Crosswalk)          
        logic [5:0] cars;
        logic [5:0] buses;
        logic [5:0] emergency;
        // Always 0 in lanes 1 & 2 (Left & Right Vehicle Lanes)
        logic [5:0] bikes;
        logic [5:0] pedestrians;
    } Sensor_T;

    typedef enum logic [3:0] {
        // Stage 1
        NS_GREEN, // Sensor driven
        NS_YELLOW, // 4s
        ALL_RED_NS, // 2s

        // Stage 2
        EW_GREEN, // Sensor driven
        EW_YELLOW, // 4s
        ALL_RED_EW, // 2s

        // Emergency Stages. These last until the emergency is cleared, then return to the previous state.
        EMERGENCY_TRANSITION,
        EMERGENCY_N,
        EMERGENCY_E,
        EMERGENCY_S,
        EMERGENCY_W,
        EMERGENCY_END
    } Intersection_Phase_T;

endpackage