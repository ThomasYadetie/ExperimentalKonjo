import java.util.Arrays;

public class ZigZag {

	public static void main(String[] args) {
		
		String data = "PAYPALISHIRING";
		System.out.println(convert(data,  2));
		// TODO Auto-generated method stub

	}
	
    public static String convert(String s, int numRows) {
    	//number of column calculator 
    	
        char [] c = s.toCharArray();
        int colSize = c.length;
        int colLimit = 0;
        boolean tt = true;
        while(colSize >= numRows)
        {
        	
        	if(tt)
        	{
        		colLimit++;
        		colSize = colSize - numRows;	
        		tt = false;
        	}
        	else
        	{
        		int temp = numRows - 2;
        		colSize = colSize - temp;
        		colLimit = colLimit + temp;
        		tt =true;      		
        	}
        	
        }
        String [][] outPutWord = new String[numRows][colLimit+1];
        boolean zig= false;
        //Arrays.fill(outPutWord, " ");
        int col = 0;
        int row = 0;
        for(int i = 0; i < c.length; i++)
        {
        	if(!zig)
        	{
        		outPutWord[row][col] = "" +c[i];
        		
        		if(row+1 == numRows)
        		{
        			zig = true;
        			row--;
        		}
        		row++;
        	}
        	else
        	{
        		row--;
        		col++;
        		outPutWord[row][col] = "" +c[i];
        		if(row == 0)
        		{
        			zig = false;
        			row++;
        		}
        	}
        }
        String outPut = "";
        for(int i = 0; i< outPutWord.length; i++)
        {
        	for(int j = 0; j < outPutWord[i].length; j++)
        	{
        		if(outPutWord[i][j] == null)
        		{
        			outPut = outPut + " ";
        		}
        		else
        		{
        			outPut = outPut + outPutWord[i][j];
        		}
        		
        	}
        	outPut = outPut + "\n";
        	
        }
        //for()
    	
    	
    	
    	return outPut;
    }

}
