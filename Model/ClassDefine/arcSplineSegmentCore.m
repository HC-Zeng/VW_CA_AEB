classdef arcSplineSegmentCore
%%
%% Properties
    properties (GetAccess = public)
        Start           = single([0 0]);
        Direction       = single(0);
        Curvature       = single(0);
        Length          = single(1);
        Center          = single([0 1e6]);
        StartTangent    = single([1 0]);
        Radius          = single(1e6);
    end

    properties (Dependent)
        EndTangent
        EndDirection
        End
    end

    % 
    properties (Constant)
        ZeroCurvature = single(1e-6);
        ZeroDistance = single(1e-4);
    end

    %% Methods
    methods

        %% Get tangent vector at end point

        function value = get.EndTangent(obj)
        coder.inline('always');
            if abs(obj.Curvature) > obj.ZeroCurvature
                alpha = obj.Direction + obj.Length * obj.Curvature;
                value = [cos(alpha) sin(alpha)];
            else
                value = obj.StartTangent;
            end
        end

        %% Get heading at end point
        function value = get.EndDirection(obj)
        coder.inline('always');
            endTangent = obj.EndTangent;
            value = atan2(endTangent(2), endTangent(1));
        end

        %% Get end point
        function value = get.End(obj)
        coder.inline('always');
            [value, ~] = obj.getStateAt(obj.Length);
        end

        %% Create a new arc spline which is a copy of another arc spline
        function newObj = duplicate(obj)
        coder.inline('always');
            newObj = arcSplineSegmentCore(obj.Start, obj.Direction, obj.Curvature, obj.Length);
        end

    end

    methods (Sealed = true)
        %% Constructor
        function obj = arcSplineSegmentCore(start, direction, curvature, arcLength)
        coder.inline('always');
            % 
            obj.Start = single(start);
            obj.Direction = obj.stepAngleTowardsPiInterval(single(direction));
            obj.Curvature = single(curvature);
            obj.Radius = obj.getRadius();
            obj.Length = max(single(arcLength), obj.ZeroDistance);

            % 
            obj.StartTangent = [cos(obj.Direction) sin(obj.Direction)];
            obj.Center = obj.Start + obj.Radius * [-obj.StartTangent(2) obj.StartTangent(1)];
        end

        %% Get radius
        function value = getRadius(obj)
        coder.inline('always');
            if abs(obj.Curvature) > obj.ZeroCurvature
                value = SafeDivideSingle(single(1), obj.Curvature);
            else
                if obj.Curvature < 0
                    value = -SafeDivideSingle(single(1), obj.Curvature);
                else
                    value = SafeDivideSingle(single(1), obj.Curvature);
                end
            end
        end

        %% Translate an arc along the circle
        function obj = shift(obj, distance)
        coder.inline('always');
            [obj.Start, obj.Direction] = obj.getStateAt(distance);
            obj.StartTangent = [cos(obj.Direction) sin(obj.Direction)];
        end

        %% Offset an arc laterally
        function obj = offset(obj, laneOffset)
        coder.inline('always');
            obj.Start = obj.rotatePointAngleOrigin([0 laneOffset] + obj.Start, ...
                obj.Direction, obj.Start);
            if abs(obj.Curvature) > obj.ZeroCurvature
                referenceCurvature = obj.Curvature;
                offsetRadius = SafeDivideSingle(single(1), obj.Curvature) - laneOffset;

                turnSign = single(sign(obj.Curvature));
                if abs(turnSign) < single(1e-5)
                    turnSign = single(1);
                end

                if abs(offsetRadius) < obj.ZeroDistance
                    obj.Curvature = turnSign / obj.ZeroDistance;
                else
                    obj.Curvature = turnSign / abs(offsetRadius);
                end
                obj.Radius = obj.getRadius();
                obj.Length = obj.Length * ...
                    SafeDivideSingle(referenceCurvature, obj.Curvature);

                % 
                if (offsetRadius * turnSign) < 0
                    obj.Direction = obj.stepAngleTowardsPiInterval(obj.Direction + single(pi));
                    obj.StartTangent = [cos(obj.Direction) sin(obj.Direction)];
                end
            else % 
                straightLineCenterPos = [-obj.StartTangent(2) obj.StartTangent(1)];
                obj.Center = obj.Start + obj.Radius * straightLineCenterPos;
            end
        end

        %% Find position and heading at a given distance from the start point
        function [pos, heading] = getStateAt(obj, distance)
        coder.inline('always');
            if abs(obj.Curvature) > obj.ZeroCurvature
                %
                openingAngle = distance * obj.Curvature;
                heading = obj.stepAngleTowardsPiInterval(obj.Direction + openingAngle);
                pos = obj.rotatePointAngleOrigin(obj.Start, openingAngle, obj.Center);
            else
                % 
                heading = obj.Direction;
                pos = obj.Start + distance * obj.StartTangent;
            end
        end

        %% Find the point on the extended circle to an arc that is closest to a given point

        function [closestPoint, direction, distance] = closestPointOnExtendedCircle(obj, inputPoint)
        coder.inline('always');
            distance = obj.distanceToPointOnExtendedCircle(inputPoint);
            [closestPoint, direction] = obj.getStateAt(distance);
        end

        %% Find the distance to a point on the extended circle to an arc that is closest
        function distance = distanceToPointOnExtendedCircle(obj, inputPoint)
        coder.inline('always');
            if abs(obj.Curvature) > obj.ZeroCurvature

                relativePosition = inputPoint - obj.Center;
                if norm(relativePosition) < obj.ZeroDistance
                    openingAngle = single(0);
                else

                    directionToInputPoint = atan2(relativePosition(2), relativePosition(1));
                    directionToStartPoint = obj.stepAngleTowardsPiInterval(obj.Direction - ...
                        sign(obj.Curvature) * single(pi / 2));
                    openingAngle = obj.stepAngleTowardsPiInterval(directionToInputPoint - ...
                        directionToStartPoint);
                end
                distance = obj.Radius * openingAngle;
            else
                % F
                relativePosition = inputPoint - obj.Start;

                % 
                distance = obj.StartTangent * relativePosition';
            end
        end

    end

    methods (Access = private)
        %% Rotate a point around an origin

        function rotatedPoint = rotatePointAngleOrigin(~, point, angle, origin)
        coder.inline('always');

            relativePosition = (point - origin)';
            cosAngle = cos(angle);
            sinAngle = sin(angle);
            rotationMatrix = [cosAngle -sinAngle; sinAngle cosAngle];
            rotatedRelativePosition = rotationMatrix * relativePosition;
            rotatedPoint = rotatedRelativePosition' + origin;
        end

        function angle = stepAngleTowardsPiInterval(~, angle)
        coder.inline('always');
            if angle < -single(pi)
                angle =  max(-single(pi), angle + single(2 * pi));
            elseif angle > single(pi)
                angle = min(single(pi), angle - single(2 * pi));
            end

        end

    end
end
