import java.util.Arrays;

public class CoinChange {
    public static void main(String[] args) {
        int[] coins = {186,419,83,408};
        int amount = 6249;
        System.out.println(coinChange(coins, amount));
    }

    public static int coinChange(int[] coins, int amount) {

        Arrays.sort(coins);

        int countChange = 0;
        int tempAmount = amount;
        int count = 0;
        for(int i = coins.length -1; i>= 0; i--) {
            while(coins[i] <= tempAmount) {
                countChange += coins[i];
                tempAmount -= coins[i];
                count++;
            }
        }
        if(countChange == amount) {
            return count;
        }
        else {
            return -1;
        }

    }
}
