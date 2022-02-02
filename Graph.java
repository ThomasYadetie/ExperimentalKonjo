import java.util.*;
public class Graph <T> {
	
    private Map<T, List<T> > graphMap = new HashMap<>();
   
	List<T> vNode = new ArrayList<T>();
	List<Boolean> foundLoop = new ArrayList<Boolean>();
	
	Stack<T> stack = new Stack<>();
	Set<T> seen = new HashSet<>();
	
	public void addVertex (T x)
	{
		graphMap.put(x, new LinkedList<T>());
	}
	
	public void addEdge(T source, T destination, boolean bidarectional)
	{
		if(!graphMap.containsKey(source))
		{
			addVertex(source);
		}
		
		if(!graphMap.containsKey(destination))
		{
			addVertex(destination);
		}
		
		graphMap.get(source).add(destination);
		
		if(bidarectional)
		{
			graphMap.get(destination).add(source);
		}

	}
	
    @Override
    public String toString()
    {
        StringBuilder builder = new StringBuilder();
  
        for (T v : graphMap.keySet()) {
            builder.append(v.toString() + ": ");
            for (T w : graphMap.get(v)) {
                builder.append(w.toString() + " ");
            }
            builder.append("\n");
        }
  
        return (builder.toString());
    }
    

    
    public boolean DFSUtil(T vertex)
    {

    	stack.push(vertex);
    	dfs(vertex);
    	
    	
    	return seen.size() == graphMap.size();
    	/*
    	dfs(vertex);
        if(foundLoop.contains(false))
        {
        	return false;
        }
        else if(foundLoop.size() == graphMap.size())
        {
        	if(foundLoop.contains(false))
        	{
        		return false;
        	}
        	else
        		return true;
        }
        
        return false;
        
        */
        	
    }
    public void dfs(T vertex)
    {
    	
    	seen.add(vertex);
    	while (!stack.isEmpty()) {
    	    T node = stack.pop(); // Take one off to visit.
    	    // Check for unseen neighbours of this node:
    	    for (T neighbour : graphMap.get(vertex)) {
    	        if (seen.contains(neighbour)) {
    	            continue; // Already seen this node.
    	        }
    	        // Otherwise, put this neighbour onto stack
    	        // and record that it has been seen.
    	        stack.push(neighbour);
    	        seen.add(neighbour);
    	    }
    	}
    	/*
    	
    	vNode.add(vertex);
        for (T w : graphMap.get(vertex)) {
        	if(vNode.contains(w))
        	{
        		foundLoop.add(false);
        	}
        	else
        	{
        		DFSUtil(w);
        	}
        	

    }
   */
    }

}
