import java.util.ArrayList;

public class PerfectFactor {
    public static void main(String[] args) {

        for (int i : perfectNumber(3)) {
            System.out.println(i);
        }
    }
    public static ArrayList<Integer>perfectNumber(int data) {
        ArrayList<Integer> retValue = new ArrayList<>();
        ArrayList<Integer> factors = new ArrayList<>();
        int numCounter = 2;
        int counter = 1;
        while(retValue.size() < data) {
            while(counter < numCounter) {
                if(numCounter % counter == 0) {
                    factors.add(counter);
                }
                counter++;
            }
            counter = 1;
            //check if it is perfect
            int checkForPerfectFactor = 0;
            for(int i = 0; i<factors.size(); i++) {
                checkForPerfectFactor = factors.get(i) + checkForPerfectFactor;
            }
            if(checkForPerfectFactor == numCounter) {
                retValue.add(numCounter);
            }

            factors = new ArrayList<>();

            numCounter ++;
        }
        return retValue;
    }
}