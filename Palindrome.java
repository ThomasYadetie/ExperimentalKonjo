
public class Palindrome {

	public static void main(String[] args) {
		// TODO Auto-generated method stub
		System.out.print(isPalindrome(0));

	}
	
    public static boolean isPalindrome(int x) {
    	int ogVal = x;
    	if(x>0)
    	{
    		int retVal = 0;
    		if(x<=9)
    		{
    			return true;
    		}
    		boolean t = true;
    		if(x % 10 == 0)
    		{
    			return false;
    		}
    		while(x >9)
    		{
    			if(t)
    			{
    				int g = (x % 10);
    				retVal = retVal + g;
    				
    				t = false;
    			}
    			else
    			{
    				int g = (x % 10);
    				retVal = retVal*10;
    				retVal = retVal+g;
    				x  = x/10;
    			}
    			
    		}
			retVal = retVal*10;
			retVal = retVal+x;
			return ogVal == retVal ?  true : false;
			
    	} else 
    	{
    		return false;
    	}
    }
}
