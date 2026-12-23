classdef arcSplineSegment < arcSplineSegmentCore
    
    %% Properties
    properties (Dependent)
        Chord
    end
    
    %% Methods
    methods
        %% Constructor
        function obj = arcSplineSegment(start, direction, curvature, arcLength)
            coder.inline('always');
            % Create object based on input.
            obj@arcSplineSegmentCore(start, direction, curvature, arcLength);
        end
        
        %% Get chord
        %
        function value = get.Chord(obj)
            coder.inline('always');
            
            endPoint = obj.End;
            normObj = norm(endPoint - obj.Start);
            if normObj > obj.ZeroDistance
                value = (endPoint - obj.Start) / normObj;
            else
                value = single([0 0]);
            end
        end
        
        %% Copy the properties of one arc spline to another arc spline
        
        function obj1 = copy(obj1, obj2)
            coder.inline('always');
            obj1.Start = obj2.Start;
            obj1.Direction = obj2.Direction;
            obj1.Curvature = obj2.Curvature;
            obj1.Length = obj2.Length;
            obj1.Center = obj2.Center;
            obj1.StartTangent = obj2.StartTangent;
            obj1.Radius = obj2.Radius;
        end
        
        %% Create a new arc spline which is a copy of another arc spline
        
        function newObj = duplicate(obj)
            coder.inline('always');
            newObj = arcSplineSegment(obj.Start, obj.Direction, obj.Curvature, obj.Length);
        end
        
        %% Split an arc into two arc spline segments
        
        
        function [obj1, obj2] = split(obj, varargin)
            coder.inline('always');
            obj1 = obj.duplicate;
            obj2 = obj.duplicate;
            if nargin > 1
                relativeDistance = max(single(0), min(single(1), single(varargin{1})));
            else
                relativeDistance = single(0.5);
            end
            obj1.Length = obj1.Length * relativeDistance;
            obj2.Length = obj2.Length * (1 - relativeDistance);
            obj2.Start = obj1.End;
            obj2.Direction = obj1.EndDirection;
            obj2.StartTangent = obj1.EndTangent;
        end
        
        %% Create a normal at a given distance from the start point
        
        function normalVector = normalAt(obj, distance)
            coder.inline('always');
            direction = obj.Direction + obj.Curvature * distance;
            normalVector = [-sin(direction) cos(direction)];
        end
        
        %% Calculate heading at the point on an arc that is closest to a given point
        
        function direction = headingAtClosestPoint(obj, position)
            coder.inline('always');
            if abs(obj.Curvature) > obj.ZeroCurvature
                % Use function closestPoint
                [~, direction, ~] = obj.closestPoint(position);
            else
                direction = obj.Direction;
            end
        end
        
        %% Calculate heading at the point on an circle that is closest to a given point
        t
        
        function direction = headingAtClosestPointOnExtendedCircle(obj, position)
            coder.inline('always');
            if abs(obj.Curvature) > obj.ZeroCurvature
                %
                [~, direction, ~] = obj.closestPointOnExtendedCircle(position);
            else
                direction = obj.Direction;
            end
        end
        
        %% Find the point on an arc that is closest to a given point
        
        
        function [closestPoint, direction, distance] = closestPoint(obj, inputPoint)
            coder.inline('always');
            
            [closestPoint, direction, distance] = closestPointOnExtendedCircle(obj, inputPoint);
            
            %
            if distance < 0
                distance = 2 * pi * abs(obj.Radius) + distance;
            end
            
            if  distance > obj.Length %
                %
                if (distance - obj.Length) > (2 * pi * abs(obj.Radius) - obj.Length) / 2
                    %
                    closestPoint = obj.Start;
                    direction = obj.Direction;
                    distance = single(0);
                else
                    %
                    closestPoint = obj.End;
                    direction = obj.EndDirection;
                    distance = obj.Length;
                end
            end
        end
        
        %% Sample an arc at equally spaced point
        
        function sampleData = sample(obj, numSamples)
            coder.inline('always');
            
            %
            sampleData = repmat(struct('Position', single([0 0]), ...
                'Tangent', single([0 0]), ...
                'Curvature', single(obj.Curvature)), [numSamples 1]);
            
            if uint32(numSamples) == uint32(1)
                sampleData.Position = obj.Start;
                sampleData.Tangent = obj.StartTangent;
                sampleData.Curvature = obj.Curvature;
            else
                if abs(obj.Curvature) > obj.ZeroCurvature
                    
                    relativeStartPosition = obj.Start - obj.Center;
                    alphaStart = atan2(relativeStartPosition(2), relativeStartPosition(1));
                    
                    %
                    openingAngle = obj.Length * obj.Curvature;
                    angleStep = openingAngle / (numSamples - 1);
                    
                    center = obj.Center;
                    radius = abs(obj.Radius);
                    
                    %
                    for jj = 1:numSamples
                        alpha = alphaStart + (jj - 1) * angleStep;
                        
                        cosAlpha = cos(alpha);
                        sinAlpha = sin(alpha);
                        
                        positionRelativeCenter = radius * [cosAlpha sinAlpha];
                        sampleData(jj).Position = center + positionRelativeCenter;
                        sampleData(jj).Tangent = sign(obj.Curvature) * [-sinAlpha cosAlpha];
                    end
                else
                    % Sample the arc if it is a straight line.
                    tangent = obj.StartTangent;
                    step = obj.Length * tangent / (numSamples - 1);
                    start = obj.Start;
                    for jj = 1:numSamples
                        sampleData(jj).Position = start + (jj - 1) * step;
                        sampleData(jj).Tangent = tangent;
                    end
                end
            end
        end
        
        %% Convert an arc spline object to a struct
        
        
        function structOut = toStruct(obj)
            coder.inline('always');
            
            structOut = struct( ...
                'Start', obj.Start, ...
                'Direction', obj.Direction, ...
                'Curvature', obj.Curvature, ...
                'Length', obj.Length);
        end
        
    end
end
